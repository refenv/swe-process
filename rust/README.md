# swe-process

The tool `swe-process`, and Rust bindings of the C library `libswe_process`. Both list the
NVMe controllers, GPUs and RDMA devices of a Linux machine. Install the C library first, from
[refenv/swe-process](https://github.com/refenv/swe-process).

```
$ swe-process list nvme
nvme0
nvme1
```

`src/main.rs` shows how to use the bindings.

This package exists to show the development and release process in
[refenv/swe-process](https://github.com/refenv/swe-process).
[yace](https://github.com/safl/yace) generates the bindings.
