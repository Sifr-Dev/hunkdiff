// hunkdiff prototype entry point (the diff tool).
fn greet(name: &str) -> String {
    format!("hello, {name}")
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() > 1 && args[1] == "--version" {