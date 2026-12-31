//! List the NVMe controllers, GPUs and RDMA devices of a Linux machine

use std::path::Path;
use std::{fs, io};

/// The kinds of devices, with the directory in sysfs and the start of the names
const CLASSES: [(&str, &str, &str); 3] = [
    ("nvme", "class/nvme", "nvme"),
    ("gpu", "class/drm", "renderD"),
    ("rdma", "class/infiniband", ""),
];

/// The names of the devices of a kind, `nvme`, `gpu` or `rdma`
///
/// `sysfs` is `/sys`, except in tests.
pub fn devices(kind: &str, sysfs: &Path) -> io::Result<Vec<String>> {
    let (_, dir, start) = CLASSES
        .iter()
        .find(|(name, _, _)| *name == kind)
        .ok_or_else(|| io::Error::new(io::ErrorKind::InvalidInput, "unknown kind"))?;
    let entries = match fs::read_dir(sysfs.join(dir)) {
        Err(error) if error.kind() == io::ErrorKind::NotFound => return Ok(vec![]),
        entries => entries?,
    };
    let mut names = vec![];
    for entry in entries {
        let entry = entry?;
        let name = entry.file_name().to_string_lossy().into_owned();
        // A GPU in partitions has a render node for each, and one is the PCI device
        let partition = kind == "gpu" && !entry.path().join("device/vendor").exists();
        if name.starts_with(start) && !partition {
            names.push(name);
        }
    }
    names.sort();
    Ok(names)
}

#[cfg(test)]
mod tests {
    use super::devices;
    use std::fs;

    #[test]
    fn a_device_is_listed_only_as_its_kind() {
        let sysfs = std::env::temp_dir().join(format!("swe-process-{}", std::process::id()));
        fs::create_dir_all(sysfs.join("class/drm/card0")).unwrap();
        fs::create_dir_all(sysfs.join("class/drm/renderD128/device")).unwrap();
        fs::write(sysfs.join("class/drm/renderD128/device/vendor"), "").unwrap();
        // A partition of the same GPU
        fs::create_dir_all(sysfs.join("class/drm/renderD129/device")).unwrap();
        let found = ["nvme", "gpu", "rdma"].map(|kind| devices(kind, &sysfs).unwrap());
        fs::remove_dir_all(&sysfs).unwrap();
        assert_eq!(found, [vec![], vec!["renderD128".to_string()], vec![]]);
    }
}
