use macroquad::prelude::*;

#[macroquad::main("hello-user")]
async fn main() {
    let mut name = String::new();
    loop {
        clear_background(BLACK);

        while let Some(c) = get_char_pressed() {
            if !c.is_control() {
                name.push(c);
            }
        }

        if is_key_pressed(KeyCode::Backspace) {
                name.pop();
        }
        
        draw_text(&format!("Hello {name}!"), 40.0, 80.0, 48.0, WHITE);

        next_frame().await
    }
}
