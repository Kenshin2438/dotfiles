def output-type [output_path: string]: nothing -> string {
  let kind = ($output_path | path type | default 'missing')
  if $kind not-in ['missing', 'file'] {
    error make --unspanned 'config.yaml must be a regular file or absent; symbolic links are not allowed.'
  }
  $kind
}

def controller-secret [output_path: string]: nothing -> string {
  if (output-type $output_path) == 'missing' {
    return (random binary 32 | encode base64)
  }

  # YAML diagnostics can include credentials from the existing config.
  let previous_config = (try {
    open --raw $output_path | from yaml --multiple single
  })
  if not ($previous_config | describe | str starts-with 'record') {
    error make --unspanned 'Cannot reuse the controller secret in config.yaml; expected a Base64-encoded 32-byte string in valid YAML.'
  }
  if 'secret' not-in ($previous_config | columns) {
    return (random binary 32 | encode base64)
  }

  let previous_secret = (try {
    let secret = ($previous_config | get secret)
    if ($secret | describe) == 'string' and ($secret | decode base64 | bytes length) == 32 {
      $secret
    }
  })
  if $previous_secret == null {
    error make --unspanned 'Cannot reuse the controller secret in config.yaml; expected a Base64-encoded 32-byte string in valid YAML.'
  }
  $previous_secret
}

def read-provider-url []: nothing -> string {
  let url = (input --suppress-output 'URL: ')
  # Reject missing authorities and whitespace before url parse can normalize them.
  let host = (try {
    if $url =~ '(?i)^https?://[^/?#\\]+(?:[/?#]|$)' and $url !~ '[\s\p{Cc}]' {
      $url | url parse | get host
    }
  })
  if $host == null or $host !~ '^(?:(?:[a-z0-9_-]+\.)*[a-z0-9_-]+\.?|\[[0-9a-f:.]+\])$' {
    error make --unspanned 'Enter an absolute HTTP or HTTPS provider URL with a valid host.'
  }
  $url
}

def tun-settings []: nothing -> string {
  let platform = $nu.os-info.name
  let settings = match $platform {
    linux => [
      '  enable: true'
      '  auto-redirect: true'
      '  strict-route: false'
      '  include-interface:'
      '    - virbr0'
    ]
    macos => [
      '  enable: false'
      '  dns-mode: native'
    ]
    windows => [
      '  enable: false'
      '  strict-route: true'
      '  dns-mode: hijack'
    ]
    _ => { error make --unspanned $"Unsupported platform: ($platform)" }
  }
  $settings | str join "\n"
}

def save-config [output_path: string, config: string] {
  let temporary = (mktemp --tmpdir-path ($output_path | path dirname) '.mihomo-config.XXXXXXXX')
  try {
    if $nu.os-info.family != 'windows' {
      ^chmod 600 $temporary
    }
    $config | save --raw --force $temporary
    output-type $output_path | ignore
    if $nu.os-info.family == 'windows' {
      # Nu's mv can fall back to deleting the target and copying on Windows.
      let command = r#'
        $ErrorActionPreference = 'Stop'
        [IO.File]::Move($env:MIHOMO_TEMP_CONFIG, $env:MIHOMO_OUTPUT_CONFIG, $true)
      '#
      with-env { MIHOMO_TEMP_CONFIG: $temporary, MIHOMO_OUTPUT_CONFIG: $output_path } {
        ^pwsh -NoProfile -NonInteractive -Command $command
      }
    } else {
      mv --force $temporary $output_path
    }
  } finally {
    rm --permanent --force $temporary
  }
}

# Build the Windows launcher using pwsh and the ps2exe module.
def "main build-launcher" [] {
  if $nu.os-info.name != 'windows' {
    error make --unspanned 'Building the Mihomo launcher requires Windows.'
  }

  cd $env.FILE_PWD
  let command = r#'
    $ErrorActionPreference = 'Stop'
    Import-Module ps2exe
    Invoke-PS2EXE -inputFile .\MihomoLauncher.ps1 -outputFile .\MihomoLauncher.exe -noConsole -requireAdmin
  '#
  ^pwsh -NoProfile -NonInteractive -Command $command
}

# Generate config.yaml for the host from the adjacent config.template.yaml.
def main [] {
  let tun = (tun-settings)
  cd ($env.FILE_PWD | path expand --strict)
  let output_path = ('config.yaml' | path expand --no-symlink)
  let kind = (output-type $output_path)
  let template_path = ('config.template.yaml' | path expand --strict)
  if $kind == 'file' and ($output_path | path expand --strict) == $template_path {
    error make --unspanned 'The output path must differ from the template path.'
  }

  let template_text = (open --raw $template_path | decode utf-8 | str replace --all "\r\n" "\n")
  let provider_url = (read-provider-url)

  let config = ($template_text
    | str replace --all '  # __PLATFORM_TUN__' $tun
    | str replace --all '__CONTROLLER_SECRET__' (controller-secret $output_path)
    | str replace --all '"__PROVIDER_URL__"' ($provider_url | to json --raw))
  save-config $output_path $config
}
