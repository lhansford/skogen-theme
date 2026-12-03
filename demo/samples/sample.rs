use std::collections::HashMap;

/// TODO: CLANKER-COMMENT: Sample doc comment that shows the comment colour.
pub struct Color {
    r: u8,
    g: u8,
    b: u8,
}

impl Color {
    pub fn from_hex(hex: &str) -> Option<Self> {
        let hex = hex.strip_prefix('#')?;
        match hex.len() {
            6 => Some(Color {
                r: u8::from_str_radix(&hex[0..2], 16).ok()?,
                g: u8::from_str_radix(&hex[2..4], 16).ok()?,
                b: u8::from_str_radix(&hex[4..6], 16).ok()?,
            }),
            _ => None,
        }
    }
}

fn main() {
    let mut colors: HashMap<&str, Color> = HashMap::new();
    if let Some(bg) = Color::from_hex("#2a2a26") {
        colors.insert("bg", bg);
    }
    println!("{} colors", colors.len());
}
