use std::process::Command;

fn swe_process(args: &[&str]) -> (Option<i32>, String) {
    let output = Command::new(env!("CARGO_BIN_EXE_swe-process"))
        .args(args)
        .output()
        .unwrap();
    let stdout = String::from_utf8(output.stdout).unwrap();
    (output.status.code(), stdout)
}

#[test]
fn the_version_is_that_of_the_crate() {
    let version = format!("swe-process {}\n", env!("CARGO_PKG_VERSION"));
    assert_eq!(swe_process(&["--version"]), (Some(0), version));
}

#[test]
fn every_kind_can_be_listed() {
    for kind in ["nvme", "gpu", "rdma"] {
        assert_eq!(swe_process(&["list", kind]).0, Some(0), "{kind}");
    }
}

#[test]
fn wrong_arguments_are_an_error() {
    for args in [&[][..], &["list"], &["list", "usb"]] {
        assert_eq!(swe_process(args), (Some(2), String::new()));
    }
}
