//! The tool swe-process, which prints the names of the devices of a machine

use std::ffi::CStr;
use std::io::{self, Write};
use std::process::ExitCode;

use swe_process::{safe, SweProcessDevice, SweProcessKind};

const USAGE: &str = "\
Usage: swe-process list KIND
       swe-process --help | --version

Print the names of the devices of this machine, one on each line

KIND is one of:
  nvme  NVMe controllers
  gpu   Render nodes of GPUs
  rdma  RDMA devices
";

const DEVICES_MAX: usize = 1024;

fn list(kind: SweProcessKind) -> io::Result<()> {
    let mut devices = vec![SweProcessDevice::default(); DEVICES_MAX];
    let mut stdout = io::stdout().lock();
    for device in safe::list(kind.0, None, &mut devices)? {
        // The library ends every name with a zero byte
        let name = unsafe { CStr::from_ptr(device.name.as_ptr()) };
        writeln!(stdout, "{}", name.to_string_lossy())?;
    }
    Ok(())
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    let kind = match args[..] {
        ["--help"] => {
            print!("{USAGE}");
            return ExitCode::SUCCESS;
        }
        ["--version"] => {
            println!("swe-process {}", env!("CARGO_PKG_VERSION"));
            return ExitCode::SUCCESS;
        }
        ["list", "nvme"] => SweProcessKind::SWE_PROCESS_KIND_NVME,
        ["list", "gpu"] => SweProcessKind::SWE_PROCESS_KIND_GPU,
        ["list", "rdma"] => SweProcessKind::SWE_PROCESS_KIND_RDMA,
        _ => {
            eprint!("{USAGE}");
            return ExitCode::from(2);
        }
    };
    if let Err(error) = list(kind) {
        eprintln!("swe-process: {error}");
        return ExitCode::FAILURE;
    }
    ExitCode::SUCCESS
}
