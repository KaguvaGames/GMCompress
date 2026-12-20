/**
 * @function_partial compress_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial compress_library_version
 * @param {Real} format
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial compress_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial compress_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial compress_set_limit
 * @param {Real} bytes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_get_limit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_level_min
 * @param {Real} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_level_max
 * @param {Real} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_level_default
 * @param {Real} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_bound
 * @param {Real} format
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_get_state
 * @returns {Struct.CompressState}
 * @function_end
 */

/**
 * @function_partial compress_set_threads
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_set_frame_budget
 * @param {Real} milliseconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_shutdown
 * @function_end
 */

/**
 * @function_partial compress_dictionary_get_id
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_dictionary_get_size
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_dictionary_destroy
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_available
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_flush
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_finish
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_is_finished
 * @param {Real} stream
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial compress_stream_total_in
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_total_out
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_stream_destroy
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_task_get_status
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_task_is_finished
 * @param {Real} task
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial compress_task_get_progress
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_task_cancel
 * @param {Real} task
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial compress_task_destroy
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial compress_task_wait
 * @param {Real} task
 * @param {Real} milliseconds
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __compress_frame
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_set_save_area
 * @param {String} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_hold_packed
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @param {Bool} checksum
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_hold_unpacked
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} limit
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_hold_dictionary
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_hold_task
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_held_read
 * @param {Buffer} destination
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_into
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @param {Bool} checksum
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_unpack_into
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_packet_pack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_packet_unpack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} destination
 * @param {Real} destination_offset
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_inspect
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Struct.CompressInfo}
 * @function_end
 */

/**
 * @function_partial __compress_checksum
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} kind
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __compress_dictionary_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_dictionary_train
 * @param {Buffer} buffer
 * @param {Array[Real]} sizes
 * @param {Real} max_size
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_stream_pack
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @param {Bool} checksum
 * @param {Real} total
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_stream_unpack
 * @param {Real} limit
 * @param {Real} dictionary
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_stream_write
 * @param {Real} stream
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_stream_read
 * @param {Real} stream
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_pack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @param {Bool} checksum
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_unpack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} limit
 * @param {Real} dictionary
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_file_pack
 * @param {String} source
 * @param {String} destination
 * @param {Real} format
 * @param {Real} level
 * @param {Real} dictionary
 * @param {Bool} checksum
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_file_unpack
 * @param {String} source
 * @param {String} destination
 * @param {Real} limit
 * @param {Real} dictionary
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_train
 * @param {Buffer} buffer
 * @param {Array[Real]} sizes
 * @param {Real} max_size
 * @param {Real} level
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_dictionary
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_kind
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_error_code
 * @param {Real} task
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __compress_task_error
 * @param {Real} task
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __compress_task_bytes
 * @param {Real} task
 * @param {Bool} out
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial CompressInfo
 * @member {Real} format
 * @member {Real} unpacked_size
 * @member {Real} packed_size
 * @member {Bool} checksum
 * @member {Real} dictionary_id
 * @member {Real} frames
 * @struct_end
 */

/**
 * @struct_partial CompressState
 * @member {Real} threads
 * @member {Real} web_workers
 * @member {Real} tasks
 * @member {Real} streams
 * @member {Real} dictionaries
 * @struct_end
 */

/**
 * @enum_partial CompressFormat
 * @member Zstd
 * @member Lz4
 * @enum_end
 */

/**
 * @enum_partial CompressError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member NotFinished
 * @member NotSupported
 * @member FileNotFound
 * @member FileFailed
 * @member DamagedData
 * @member CutShort
 * @member TooLarge
 * @member WrongDictionary
 * @member UnknownFormat
 * @member BufferTooSmall
 * @member Cancelled
 * @member TrainingFailed
 * @enum_end
 */

/**
 * @enum_partial CompressStatus
 * @member None
 * @member Waiting
 * @member Running
 * @member Done
 * @member Failed
 * @member Cancelled
 * @enum_end
 */

/**
 * @enum_partial CompressChecksum
 * @member XXH32
 * @member XXH64
 * @enum_end
 */

