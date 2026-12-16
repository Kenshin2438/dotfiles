def controller-secret [output_path: string]: nothing -> string {
  if ($output_path | path type) == 'file' {
    let previous_secret = (open --raw $output_path | decode utf-8
      | parse --regex '(?m)^secret: "(?<secret>[A-Za-z0-9+/]{43}=)"\r?$'
      | get --optional 0.secret)
    if $previous_secret != null {
      return $previous_secret
    }
  }

  random binary 32 | encode base64
}

def tun-settings []: nothing -> string {
  let platform = $nu.os-info.name
  match $platform {
    linux => ([
      '  auto-redirect: true'
      '  strict-route: false'
      '  include-interface:'
      '    - virbr0'
    ] | str join "\n")
    macos => '  dns-mode: native'
    windows => "  strict-route: true\n  dns-mode: hijack"
    _ => { error make --unspanned $"Unsupported platform: ($platform)" }
  }
}

def save-config [output_path: string, config: string] {
  if $nu.os-info.family == 'windows' {
    $config | save --raw --force $output_path
    return
  }

  let temporary = (mktemp --tmpdir-path ($output_path | path dirname) '.mihomo-config.XXXXXXXX')
  try {
    ^chmod 600 $temporary
    $config | save --raw --force $temporary
    mv --force $temporary $output_path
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
  cd $env.FILE_PWD
  let template_path = ('config.template.yaml' | path expand --strict)
  let output_path = ('config.yaml' | path expand)
  if $output_path == $template_path {
    error make --unspanned 'The output path must differ from the template path.'
  }
  let output_type = ($output_path | path type | default 'missing')
  if $output_type not-in ['missing', 'file'] {
    error make --unspanned $"The output path is not a regular file: ($output_path)"
  }

  let template_text = (open --raw $template_path | decode utf-8 | str replace --all "\r\n" "\n")
  let provider_url = (input --suppress-output 'URL: ')
  if ($provider_url | is-empty) {
    error make --unspanned 'A provider URL is required.'
  }

  let config = ($template_text
    | str replace --all '  # __PLATFORM_TUN__' $tun
    | str replace --all '__CONTROLLER_SECRET__' (controller-secret $output_path)
    | str replace --all '"__PROVIDER_URL__"' ($provider_url | to json --raw))
  save-config $output_path $config
}
