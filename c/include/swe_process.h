/**
 * List the NVMe controllers, GPUs and RDMA devices of a Linux machine
 *
 * yace generates the Python and Rust bindings from this header.
 *
 * SPDX-FileCopyrightText: 2026 Simon A. F. Lund
 * SPDX-License-Identifier: BSD-3-Clause
 *
 * @file swe_process.h
 */
#ifndef SWE_PROCESS_H
#define SWE_PROCESS_H

#include <stddef.h>
#include <stdint.h>
#include <sys/types.h>

/**
 * Kinds of devices
 */
enum swe_process_kind {
	SWE_PROCESS_KIND_NVME = 0, ///< NVMe controllers, such as nvme0
	SWE_PROCESS_KIND_GPU = 1,  ///< Render nodes of GPUs, such as renderD128
	SWE_PROCESS_KIND_RDMA = 2, ///< RDMA devices, such as mlx5_0
};

/**
 * A device of the machine
 */
struct swe_process_device {
	char name[64]; ///< Name of the device in sysfs
};

/**
 * List the devices of a kind, sorted by name
 *
 * @param kind The kind of devices, one of enum swe_process_kind
 * @param sysfs Path to sysfs, or NULL for /sys
 * @arrparam[out] devices Where to copy the devices to
 * @param devices_len The number of devices that fit
 *
 * @return The number of devices copied, or a negative errno
 *
 * @nullable sysfs
 * @errno
 */
ssize_t
swe_process_list(uint32_t kind, const char *sysfs, struct swe_process_device *devices,
		 size_t devices_len);

#endif /* SWE_PROCESS_H */
