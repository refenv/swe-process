#include <dirent.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include <swe_process.h>

/* The directory of each kind in sysfs, and how the names of its devices start */
static const struct {
	const char *dir;
	const char *prefix;
} classes[] = {
	[SWE_PROCESS_KIND_NVME] = {"class/nvme", "nvme"},
	[SWE_PROCESS_KIND_GPU] = {"class/drm", "renderD"},
	[SWE_PROCESS_KIND_RDMA] = {"class/infiniband", ""},
};

static int
compare(const void *a, const void *b)
{
	const struct swe_process_device *x = a, *y = b;

	return strcmp(x->name, y->name);
}

/* A partitioned GPU has a render node for each partition; one is a PCI device */
static int
is_partition(int dirfd, const char *name)
{
	char path[300];

	snprintf(path, sizeof(path), "%s/device/vendor", name);
	return faccessat(dirfd, path, F_OK, 0) != 0;
}

ssize_t
swe_process_list(uint32_t kind, const char *sysfs, struct swe_process_device *devices,
		 size_t devices_len)
{
	struct dirent *entry;
	size_t count = 0;
	char path[4096];
	int err;
	DIR *dir;

	if (kind >= sizeof(classes) / sizeof(classes[0]) || (!devices && devices_len)) {
		return -EINVAL;
	}

	err = snprintf(path, sizeof(path), "%s/%s", sysfs ? sysfs : "/sys", classes[kind].dir);
	if (err < 0 || (size_t)err >= sizeof(path)) {
		return -ENAMETOOLONG;
	}

	dir = opendir(path);
	if (!dir) {
		return errno == ENOENT ? 0 : -errno;
	}

	while (errno = 0, (entry = readdir(dir))) {
		const char *name = entry->d_name;
		size_t len = strlen(name);

		if (name[0] == '.' ||
		    strncmp(name, classes[kind].prefix, strlen(classes[kind].prefix))) {
			continue;
		}
		if (kind == SWE_PROCESS_KIND_GPU && is_partition(dirfd(dir), name)) {
			continue;
		}
		if (count == devices_len) {
			closedir(dir);
			return -ENOSPC;
		}
		if (len >= sizeof(devices->name)) {
			closedir(dir);
			return -ENAMETOOLONG;
		}
		memset(&devices[count], 0, sizeof(*devices));
		memcpy(devices[count].name, name, len);
		count++;
	}
	err = errno;
	closedir(dir);
	if (err) {
		return -err;
	}

	if (count) {
		qsort(devices, count, sizeof(*devices), compare);
	}
	return count;
}
