# SPDX-License-Identifier: MIT
class_name UserFolder
extends RefCounted
## Where the game keeps its own files (settings, saves, achievements):
## user://, or, in a portable build, a user_data folder beside the .exe.
## A portable build is an exported game with a file named ._sc_ (or _sc_)
## beside its .exe: the mark Godot's editor uses for its self-contained
## mode. An exported game doesn't follow the mark by itself, so the game
## checks for it here. Godot's log still goes to user://logs: the engine
## opens it before any script runs.

## The files beside the .exe that make a build portable.
const MARKS: Array[String] = ["._sc_", "_sc_"]
## The folder beside the .exe that a portable build keeps its files in.
const PORTABLE_FOLDER := "user_data"


## The folder for the game's files, ending in "/". The arguments are for
## the tests: the folder of the .exe, and whether the game is exported.
static func root(exe_folder := OS.get_executable_path().get_base_dir(),
		exported := OS.has_feature("template")) -> String:
	if exported:
		for mark in MARKS:
			if FileAccess.file_exists(exe_folder.path_join(mark)):
				return exe_folder.path_join(PORTABLE_FOLDER) + "/"
	return "user://"


## Where the file or folder `name` goes, such as "settings.cfg".
static func path(name: String) -> String:
	return root() + name


## Whether this is a portable build.
static func is_portable() -> bool:
	return root() != "user://"
