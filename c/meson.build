project('swe-process', 'c',
  version: '0.1.0',
  license: 'BSD-3-Clause',
  default_options: ['c_std=gnu11', 'warning_level=2', 'werror=true'],
)

include = include_directories('include')
install_headers('include/swe_process.h')

library = library('swe_process', 'src/swe_process.c',
  include_directories: include,
  version: meson.project_version(),
  soversion: '0',
  install: true,
)
import('pkgconfig').generate(library,
  description: 'List the NVMe controllers, GPUs and RDMA devices of a Linux machine',
)

test('list', executable('test_list', 'tests/test_list.c',
  include_directories: include,
  link_with: library,
))
