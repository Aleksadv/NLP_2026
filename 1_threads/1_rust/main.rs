use std::sync::{Arc, Mutex};
use std::thread;
fn main() {
    let stock = Arc::new(Mutex::new(20u32));
    let mut workers = Vec::new();
    for _ in 0..4 {
        let stock = Arc::clone(&stock);
        workers.push(thread::spawn(move || {
            let mut sold = 0;
            for _ in 0..10 {
                let mut left = stock.lock().unwrap();
                if *left > 0 { *left -= 1; sold += 1; }
            }
            sold
        }));
    }
    let sold: u32 = workers.into_iter().map(|w| w.join().unwrap()).sum();
    println!("sold={sold} refused={} left={}", 40-sold, stock.lock().unwrap());
}
