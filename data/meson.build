install_data(
  'dev.sinty.desktop.gschema.xml',
  install_dir: get_option('datadir') / 'glib-2.0' / 'schemas'
)
unit_conf = configuration_data()
unit_conf.set('BINDIR', get_option('prefix') / get_option('bindir'))
unit_conf.set('LIBEXECDIR', get_option('prefix') / get_option('libexecdir'))
foreach unit : ['singularity-polkit-agent.service', 'xdg-desktop-portal-singularity.service']
  configure_file(
    input: 'systemd' / unit + '.in',
    output: unit,
    configuration: unit_conf,
    install_dir: get_option('prefix') / 'lib' / 'systemd' / 'user'
  )
endforeach
configure_file(
  input: 'dbus/org.freedesktop.impl.portal.desktop.singularity.service.in',
  output: 'org.freedesktop.impl.portal.desktop.singularity.service',
  configuration: unit_conf,
  install_dir: get_option('datadir') / 'dbus-1' / 'services'
)
install_data(
  'singularity.portal',
  install_dir: get_option('datadir') / 'xdg-desktop-portal' / 'portals'
)
install_data(
  'singularity-portals.conf',
  install_dir: get_option('datadir') / 'xdg-desktop-portal'
)
install_data(
  'udev/60-singularity-ddc.rules',
  install_dir: get_option('prefix') / 'lib' / 'udev' / 'rules.d'
)
install_data(
  'udev/singularity-ddc.conf',
  install_dir: get_option('prefix') / 'lib' / 'modules-load.d'
)
install_data(
  'accountsservice/com.singularity.Desktop.xml',
  install_dir: get_option('datadir') / 'accountsservice' / 'interfaces'
)

releases = meson.project_source_root() / 'releases'
latest = run_command('sh', '-c', 'ls "$1" | grep "[.]json$" | sort -V | tail -n 1', 'latest', releases,
  check: true).stdout().strip()
install_data(
  releases / latest,
  rename: 'release.json',
  install_dir: get_option('datadir') / 'singularity-desktop'
)
