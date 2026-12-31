#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <swe_process.h>

#define CHECK(cond)                                                                \
	do {                                                                       \
		if (!(cond)) {                                                     \
			fprintf(stderr, "%s:%d: %s\n", __FILE__, __LINE__, #cond); \
			exit(1);                                                   \
		}                                                                  \
	} while (0)

int
main(void)
{
	char sysfs[] = "/tmp/swe-process-XXXXXX";
	struct swe_process_device devices[4];
	char cmd[1024];

	CHECK(mkdtemp(sysfs));
	CHECK(swe_process_list(SWE_PROCESS_KIND_NVME, sysfs, devices, 4) == 0);

	/* renderD129 is a partition of the GPU renderD128 */
	snprintf(cmd, sizeof(cmd),
		 "cd %s && mkdir -p class/nvme/nvme1 class/nvme/nvme0 class/infiniband/mlx5_0"
		 " class/drm/card0 class/drm/renderD128/device class/drm/renderD129/device"
		 " && touch class/drm/renderD128/device/vendor",
		 sysfs);
	CHECK(system(cmd) == 0);

	CHECK(swe_process_list(SWE_PROCESS_KIND_NVME, sysfs, devices, 4) == 2);
	CHECK(!strcmp(devices[0].name, "nvme0"));
	CHECK(!strcmp(devices[1].name, "nvme1"));

	CHECK(swe_process_list(SWE_PROCESS_KIND_GPU, sysfs, devices, 4) == 1);
	CHECK(!strcmp(devices[0].name, "renderD128"));

	CHECK(swe_process_list(SWE_PROCESS_KIND_RDMA, sysfs, devices, 4) == 1);
	CHECK(!strcmp(devices[0].name, "mlx5_0"));

	CHECK(swe_process_list(SWE_PROCESS_KIND_NVME, sysfs, devices, 1) == -ENOSPC);
	CHECK(swe_process_list(3, sysfs, devices, 4) == -EINVAL);

	snprintf(cmd, sizeof(cmd), "rm -r %s", sysfs);
	CHECK(system(cmd) == 0);
	return 0;
}
