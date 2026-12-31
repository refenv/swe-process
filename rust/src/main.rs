use std::path::Path;
use std::process::ExitCode;

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let [command, kind] = args.as_slice() else {
        eprintln!("usage: swe-process list nvme|gpu|rdma");
        return ExitCode::from(2);
    };
    if command != "list" {
        eprintln!("unknown command: {command}");
        return ExitCode::from(2);
    }
    match swe_process::devices(kind, Path::new("/sys")) {
        Ok(names) => {
            names.iter().for_each(|name| println!("{name}"));
            ExitCode::SUCCESS
        }
        Err(error) => {
            eprintln!("{kind}: {error}");
            ExitCode::FAILURE
        }
    }
}
