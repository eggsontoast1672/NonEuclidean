package engine

import "core:fmt"

import gl "vendor:OpenGL"
import "vendor:glfw"

GH_SCREEN_WIDTH :: 1280
GH_SCREEN_HEIGHT :: 720
GH_TITLE :: "Non-Euclidean Worlds Engine"

EngineState :: struct {
	window: glfw.WindowHandle,
}

state: EngineState

run :: proc() {
	// TODO: Error handling
	if !glfw.Init() {
		fmt.eprintln("error: failed to initialize GLFW")
		return
	}

	defer glfw.Terminate()

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
	// This project makes use of legacy OpenGL features, so we cannot jump to using the core profile
	// yet. It would be nice to migrate to core later, but only once I understand everything going
	// on with the OpenGL code.
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_COMPAT_PROFILE)

	state.window = glfw.CreateWindow(GH_SCREEN_WIDTH, GH_SCREEN_HEIGHT, GH_TITLE, nil, nil)
	if state.window == nil {
		fmt.eprintln("error: failed to create window")
		return
	}

	defer glfw.DestroyWindow(state.window)

	glfw.MakeContextCurrent(state.window)
	gl.load_up_to(3, 3, glfw.gl_set_proc_address)

	for !glfw.WindowShouldClose(state.window) {
		glfw.PollEvents()
		gl.Clear(gl.COLOR_BUFFER_BIT)
		glfw.SwapBuffers(state.window)

		// Don't forget to clean up!
		free_all(context.temp_allocator)
	}
}
