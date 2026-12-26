package engine

import "core:log"
import "core:os"
import "core:strings"

import gl "vendor:OpenGL"

Shader :: struct {
	attribs: [dynamic]string,
	vert_id: u32,
	frag_id: u32,
	prog_id: u32,
	mvp_id:  u32,
	mv_id:   u32,
}

@(private = "file")
load_shader_source :: proc(path: string) -> cstring {
	// TODO: We just allocated a byte buffer for the contents of the file, and we proceed to clone
	// everything into a `cstring`. This incurs an O(N) operation when all we really need is to add
	// one null-byte to the end of the source. Then again, this function will only be called a few
	// times at the start of the program, so maybe it does not matter.
	data, success := os.read_entire_file(path, context.temp_allocator)
	if success != nil {
		log.error("failed to load shader source code")
		os.exit(1)
	}

	return strings.clone_to_cstring(string(data), context.temp_allocator)
}

@(private = "file")
compile_shader_source :: proc(source: ^cstring, type: u32) -> u32 {
	shader := gl.CreateShader(type)
	gl.ShaderSource(shader, 1, source, nil)
	gl.CompileShader(shader)
	return shader
}

@(private = "file")
shader_is_valid :: proc(shader: u32) -> bool {
	is_valid: i32
	gl.GetShaderiv(shader, gl.COMPILE_STATUS, &is_valid)
	return is_valid != 0
}

@(private = "file")
retrieve_shader_log :: proc(shader: u32) -> string {
	length: i32
	gl.GetShaderiv(shader, gl.INFO_LOG_LENGTH, &length)
	// We use the name `info_log` instead of just `log` to avoid conflict with the imported
	// `"vendor:log"` package.
	info_log := make([]byte, length, context.temp_allocator)
	gl.GetShaderInfoLog(shader, length, nil, &info_log[0])
	return string(info_log)
}

@(private = "file")
read_shader_attribs :: proc(source: cstring) -> [dynamic]string {
	attribs := make([dynamic]string, context.temp_allocator)
	remaining := string(source)

	for {
		attrib_index := strings.index(remaining, "\nin ")
		if attrib_index == -1 {
			break
		}

		// We assume that `end_index` is valid, since the lack of a semicolon would indicate a
		// syntax error. If we got to this place in the code, there is no syntax error in the
		// source, so we are okay.
		remaining = remaining[attrib_index + 4:]
		end_index := strings.index_rune(remaining, ';')
		assert(end_index != -1)
		start_index := end_index - 1
		for remaining[start_index] != ' ' {
			start_index -= 1
		}

		append(&attribs, remaining[start_index + 1:end_index - start_index - 1])
		remaining = remaining[end_index + 1:]
	}

	return attribs
}

@(private = "file")
load_shader :: proc(path: string, type: u32) -> (u32, [dynamic]string) {
	source := load_shader_source(path)
	shader := compile_shader_source(&source, type)

	if !shader_is_valid(shader) {
		shader_log := retrieve_shader_log(shader)
		log_file_path := get_shader_log_path(path)
		dump_shader_log(log_file_path, shader_log)
	}

	if type == gl.VERTEX_SHADER {
		attribs := read_shader_attribs(source)
		return shader, attribs
	} else {
		return shader, nil
	}
}

shader_create :: proc(name: string) {}
shader_delete :: proc(shader: ^Shader) {}
shader_use :: proc(shader: Shader) {}
shader_set_mvp :: proc(shader: ^Shader, mvp: ^f32, mv: ^f32) {}
