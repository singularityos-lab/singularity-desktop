project('singularity-desktop', 'c', version: '0.1.0')

i18n = import('i18n')

subdir('data')
subdir('po')

install_subdir('data/icons/hicolor',
  install_dir: get_option('datadir') / 'icons',
  strip_directory: false)
