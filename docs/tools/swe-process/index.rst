swe-process
===========

``swe-process`` prints the names of the devices of a machine, one on each line. It is
written in Rust and uses the bindings of the library.

.. literalinclude:: usage.cmd
   :language: bash

.. literalinclude:: usage.out
   :language: text

list nvme
---------

List the NVMe controllers. The output is from a virtual machine with 11 emulated NVMe
controllers:

.. literalinclude:: list_nvme.cmd
   :language: bash

.. literalinclude:: list_nvme.out
   :language: text

list gpu
--------

List the render nodes of the GPUs. A GPU that is divided into partitions is listed once.

list rdma
---------

List the RDMA devices.

Exit status
-----------

The exit status is 0 on success, also when the machine has no device of the kind. It is
1 if the devices cannot be listed, and 2 if the arguments are wrong.
