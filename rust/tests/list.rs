use std::ffi::{CStr, CString};
use std::fs;

use swe_process::{safe, SweProcessDevice, SweProcessKind};

#[test]
fn a_device_is_listed_only_as_its_kind() {
    let sysfs = std::env::temp_dir().join(format!("swe-process-{}", std::process::id()));
    fs::create_dir_all(sysfs.join("class/nvme/nvme0")).unwrap();
    let path = CString::new(sysfs.to_str().unwrap()).unwrap();
    let mut devices = [SweProcessDevice::default(); 4];

    let found = safe::list(
        SweProcessKind::SWE_PROCESS_KIND_NVME.0,
        Some(&path),
        &mut devices,
    );
    let names: Vec<_> = found
        .unwrap()
        .iter()
        .map(|device| unsafe { CStr::from_ptr(device.name.as_ptr()) }.to_owned())
        .collect();
    let gpus = safe::list(
        SweProcessKind::SWE_PROCESS_KIND_GPU.0,
        Some(&path),
        &mut devices,
    )
    .unwrap()
    .len();
    fs::remove_dir_all(&sysfs).unwrap();

    assert_eq!(names, [c"nvme0".to_owned()]);
    assert_eq!(gpus, 0);
}

#[test]
fn an_unknown_kind_is_an_error() {
    let error = safe::list(3, None, &mut []).unwrap_err();
    assert_eq!(error.kind(), std::io::ErrorKind::InvalidInput);
}
