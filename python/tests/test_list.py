import pytest

import swe_process


@pytest.mark.parametrize(
    "kind, path",
    [
        (swe_process.SWE_PROCESS_KIND_NVME, "class/nvme/nvme0"),
        (swe_process.SWE_PROCESS_KIND_RDMA, "class/infiniband/mlx5_0"),
    ],
)
def test_a_device_is_listed_only_as_its_kind(tmp_path, kind, path):
    (tmp_path / path).mkdir(parents=True)
    found = {
        k: [device.name.decode() for device in swe_process.list(k, str(tmp_path), 4)]
        for k in swe_process.SweProcessKind
    }
    assert found.pop(kind) == [path.rpartition("/")[2]]
    assert not any(found.values())


def test_an_unknown_kind_is_an_error():
    with pytest.raises(OSError):
        swe_process.list(3, None, 4)
