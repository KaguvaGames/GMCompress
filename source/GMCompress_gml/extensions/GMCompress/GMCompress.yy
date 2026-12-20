{
  "$GMExtension": "",
  "%Name": "GMCompress",
  "androidactivityinject": null,
  "androidclassname": "GMCompress",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMCompress",
  "copyToTargets": -1,
  "description": "Fast compression with Zstandard and LZ4: buffers, streams, files, network messages, dictionaries",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMCompress.ext",
      "final": "compress_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__compress_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_library_version",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} format\n@returns {String}",
          "externalName": "__EXT_NATIVE__compress_library_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_library_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__compress_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_set_limit",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} bytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_set_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_set_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_get_limit",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_get_limit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_get_limit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_level_min",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} format\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_level_min",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_level_min",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_level_max",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} format\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_level_max",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_level_max",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_level_default",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} format\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_level_default",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_level_default",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_bound",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} format\n@param {Real} size\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_bound",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_bound",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_get_state",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__compress_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_set_threads",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} count\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_set_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_set_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_set_frame_budget",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_set_frame_budget",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_set_frame_budget",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_dictionary_get_id",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} dictionary\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_dictionary_get_id",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_dictionary_get_id",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_dictionary_get_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} dictionary\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_dictionary_get_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_dictionary_get_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_dictionary_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} dictionary\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_dictionary_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_dictionary_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_available",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_available",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_available",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_flush",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_flush",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_flush",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_finish",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_finish",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_finish",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_is_finished",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_is_finished",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_is_finished",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_total_in",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_total_in",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_total_in",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_total_out",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_total_out",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_total_out",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_stream_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} stream\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_stream_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_stream_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_get_status",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_get_status",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_get_status",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_is_finished",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_is_finished",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_is_finished",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_get_progress",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_get_progress",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_get_progress",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_cancel",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_cancel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_cancel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "compress_task_wait",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} task\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__compress_task_wait",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "compress_task_wait",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_frame",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_frame",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_set_save_area",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} path\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_set_save_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_set_save_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_hold_packed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_hold_packed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_hold_packed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_hold_unpacked",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_hold_unpacked",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_hold_unpacked",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_hold_dictionary",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} dictionary\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_hold_dictionary",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_hold_dictionary",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_hold_task",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_hold_task",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_hold_task",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_held_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_held_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_held_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_into",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_into",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_into",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_unpack_into",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_unpack_into",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_unpack_into",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_packet_pack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_packet_pack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_packet_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_packet_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_packet_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_packet_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_inspect",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_inspect",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_inspect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_checksum",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE____compress_checksum",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_checksum",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_dictionary_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_dictionary_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_dictionary_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_dictionary_train",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_dictionary_train",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_dictionary_train",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_stream_pack",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} format\n@param {Real} level\n@param {Real} dictionary\n@param {Real} checksum\n@param {Real} total\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_stream_pack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_stream_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_stream_unpack",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} limit\n@param {Real} dictionary\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_stream_unpack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_stream_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_stream_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_stream_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_stream_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_stream_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_stream_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_stream_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_task_pack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_pack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_task_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_task_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_task_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_task_file_pack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_file_pack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_task_file_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_task_file_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_file_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_task_file_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____compress_task_train",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_train",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____compress_task_train",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_task_dictionary",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_dictionary",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_task_dictionary",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_task_kind",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_kind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_task_kind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_task_error_code",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_task_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_task_error",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} task\n@returns {String}",
          "externalName": "__EXT_NATIVE____compress_task_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_task_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__compress_task_bytes",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} task\n@param {Real} out\n@returns {Real}",
          "externalName": "__EXT_NATIVE____compress_task_bytes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__compress_task_bytes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMCompress_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMCompress_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMCompress_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMCompress_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMCompress_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMCompress_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMCompress.js",
          "name": "GMCompress.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMCompress.dll",
          "name": "GMCompress.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMCompress.dylib",
          "name": "libGMCompress.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMCompress.so",
          "name": "libGMCompress.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMCompress.xcframework",
      "embed": 0,
      "name": "GMCompress.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMCompress",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMCompress",
    "path": "folders/GMCompress.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}