// Runs a Luau file with a minimal `require(path)` that loads other .luau files
// relative to the current working directory. Pure-logic tests only.
use mlua::{Lua, Result, Value};
use std::{env, fs};

fn main() -> Result<()> {
    let path = env::args().nth(1).expect("usage: luau-runner <file.luau>");
    let lua = Lua::new();
    let require = lua.create_function(|lua, p: String| {
        let file = if p.ends_with(".luau") { p.clone() } else { format!("{p}.luau") };
        let src = fs::read_to_string(&file)
            .map_err(|e| mlua::Error::RuntimeError(format!("require {file}: {e}")))?;
        lua.load(&src).set_name(&file).eval::<Value>()
    })?;
    lua.globals().set("requireFile", require)?;
    let src = fs::read_to_string(&path).expect("read test file");
    lua.load(&src).set_name(&path).exec()
}
