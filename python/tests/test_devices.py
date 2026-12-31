import pytest

from swe_process import devices


@pytest.mark.parametrize(
    "kind, path",
    [
        ("nvme", "class/nvme/nvme0"),
        ("gpu", "class/drm/renderD128"),
        ("rdma", "class/infiniband/mlx5_0"),
    ],
)
def test_a_device_is_listed_only_as_its_kind(tmp_path, kind, path):
    (tmp_path / path / "device").mkdir(parents=True)
    (tmp_path / path / "device/vendor").touch()
    (tmp_path / "class/drm/card0").mkdir(parents=True)
    found = {k: devices(k, tmp_path) for k in ("nvme", "gpu", "rdma")}
    assert found.pop(kind) == [path.rpartition("/")[2]]
    assert not any(found.values())


def test_the_partitions_of_a_gpu_are_one_gpu(tmp_path):
    for node in ("renderD128", "renderD129", "renderD130"):
        (tmp_path / "class/drm" / node / "device").mkdir(parents=True)
    (tmp_path / "class/drm/renderD128/device/vendor").touch()
    assert devices("gpu", tmp_path) == ["renderD128"]
