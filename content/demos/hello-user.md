+++
title = "hello-user"
date = 2026-12-26
description = ""
template = "demo.html"
[extra]
demo = "hello-user"
lang = "Rust / WASM"
source = ""
+++

So the process for doing this was running ->
```powershell
& "C:\Program Files\Git\bin\bash.exe" new-demo.sh rust hello-user
```
and then I go to the demo folder and can edit main.rs
after that all the running code needs to go between `clear_background(BLACK);` & `next_frame().await` because the loop redraws the screen (this is a behavior of macroquad which is just easy for me to implement on this site so I can use rust in a way users can interact with).

Another thing to note - I need to run 
```powershell
& "C:\Program Files\Git\bin\bash.exe" build-demos.sh
```
in order to see changes reflected when I make changes to my demo code.

On another note: today I learned that `get_char_pressed()` returns `None` if backspace is pressed, so yeah, dont put that in the while loop if youre making a program like mine.