Getting started
===============

Install Meson, a C compiler and Rust. On Debian and Ubuntu, these are the packages
``meson``, ``build-essential`` and ``cargo``. Then build and install the library and the
tool from the source archive of a
`release <https://github.com/refenv/swe-process/releases>`_:

.. code-block:: console

   $ tar -xzf swe-process-src-*.tar.gz && cd swe-process-src-*/
   $ meson setup build c
   $ sudo meson install -C build
   $ sudo ldconfig
   $ cargo install --path rust

List the NVMe controllers of the machine:

.. code-block:: console

   $ swe-process list nvme

Use the library in your program:

.. tab-set::

   .. tab-item:: C

      .. code-block:: c

         #include <stdio.h>
         #include <swe_process.h>

         int
         main(void)
         {
         	struct swe_process_device devices[64];
         	ssize_t count = swe_process_list(SWE_PROCESS_KIND_NVME, NULL, devices, 64);

         	for (ssize_t i = 0; i < count; i++) {
         		puts(devices[i].name);
         	}
         	return count < 0;
         }

      Compile it with ``cc example.c $(pkg-config --cflags --libs swe_process)``.

   .. tab-item:: Python

      .. code-block:: python

         import swe_process

         for device in swe_process.list(swe_process.SWE_PROCESS_KIND_NVME, None, 64):
             print(device.name.decode())

   .. tab-item:: Rust

      .. code-block:: rust

         use std::ffi::CStr;

         use swe_process::{safe, SweProcessDevice, SweProcessKind};

         fn main() -> std::io::Result<()> {
             let mut devices = [SweProcessDevice::default(); 64];
             let nvme = SweProcessKind::SWE_PROCESS_KIND_NVME.0;
             for device in safe::list(nvme, None, &mut devices)? {
                 let name = unsafe { CStr::from_ptr(device.name.as_ptr()) };
                 println!("{}", name.to_string_lossy());
             }
             Ok(())
         }
