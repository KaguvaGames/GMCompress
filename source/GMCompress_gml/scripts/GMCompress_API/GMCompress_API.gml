// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum CompressFormat
{
    Zstd = 0,
    Lz4 = 1
}

enum CompressError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    NotFinished = -4,
    NotSupported = -5,
    FileNotFound = -6,
    FileFailed = -7,
    DamagedData = -8,
    CutShort = -9,
    TooLarge = -10,
    WrongDictionary = -11,
    UnknownFormat = -12,
    BufferTooSmall = -13,
    Cancelled = -14,
    TrainingFailed = -15
}

enum CompressStatus
{
    None = 0,
    Waiting = 1,
    Running = 2,
    Done = 3,
    Failed = 4,
    Cancelled = 5
}

enum CompressChecksum
{
    XXH32 = 0,
    XXH64 = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.CompressInfo}
 */
function CompressInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1380227069;

    self.format = undefined;
    self.unpacked_size = undefined;
    self.packed_size = undefined;
    self.checksum = undefined;
    self.dictionary_id = undefined;
    self.frames = undefined;

}

/**
 * @returns {Struct.CompressState}
 */
function CompressState() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1952601646;

    self.threads = undefined;
    self.web_workers = undefined;
    self.tasks = undefined;
    self.streams = undefined;
    self.dictionaries = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __CompressInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.CompressInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __CompressInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: format, type: Float64
        if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
        buffer_write(_buffer, buffer_f64, self.format);

        // field: unpacked_size, type: Float64
        if (!is_numeric(self.unpacked_size)) show_error($"{_where} :: self.unpacked_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.unpacked_size);

        // field: packed_size, type: Float64
        if (!is_numeric(self.packed_size)) show_error($"{_where} :: self.packed_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.packed_size);

        // field: checksum, type: Bool
        if (!is_bool(self.checksum)) show_error($"{_where} :: self.checksum expected bool", true);
        buffer_write(_buffer, buffer_bool, self.checksum);

        // field: dictionary_id, type: Float64
        if (!is_numeric(self.dictionary_id)) show_error($"{_where} :: self.dictionary_id expected number", true);
        buffer_write(_buffer, buffer_f64, self.dictionary_id);

        // field: frames, type: Float64
        if (!is_numeric(self.frames)) show_error($"{_where} :: self.frames expected number", true);
        buffer_write(_buffer, buffer_f64, self.frames);

    }
}

/**
 * @func __CompressInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.CompressInfo}
 * @ignore
 */
function __CompressInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new CompressInfo();
    with (_inst)
    {
        // field: format, type: Float64
        self.format = buffer_read(_buffer, buffer_f64);

        // field: unpacked_size, type: Float64
        self.unpacked_size = buffer_read(_buffer, buffer_f64);

        // field: packed_size, type: Float64
        self.packed_size = buffer_read(_buffer, buffer_f64);

        // field: checksum, type: Bool
        self.checksum = bool(buffer_read(_buffer, buffer_bool));

        // field: dictionary_id, type: Float64
        self.dictionary_id = buffer_read(_buffer, buffer_f64);

        // field: frames, type: Float64
        self.frames = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __CompressState_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.CompressState} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __CompressState_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: threads, type: Float64
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_f64, self.threads);

        // field: web_workers, type: Float64
        if (!is_numeric(self.web_workers)) show_error($"{_where} :: self.web_workers expected number", true);
        buffer_write(_buffer, buffer_f64, self.web_workers);

        // field: tasks, type: Float64
        if (!is_numeric(self.tasks)) show_error($"{_where} :: self.tasks expected number", true);
        buffer_write(_buffer, buffer_f64, self.tasks);

        // field: streams, type: Float64
        if (!is_numeric(self.streams)) show_error($"{_where} :: self.streams expected number", true);
        buffer_write(_buffer, buffer_f64, self.streams);

        // field: dictionaries, type: Float64
        if (!is_numeric(self.dictionaries)) show_error($"{_where} :: self.dictionaries expected number", true);
        buffer_write(_buffer, buffer_f64, self.dictionaries);

    }
}

/**
 * @func __CompressState_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.CompressState}
 * @ignore
 */
function __CompressState_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new CompressState();
    with (_inst)
    {
        // field: threads, type: Float64
        self.threads = buffer_read(_buffer, buffer_f64);

        // field: web_workers, type: Float64
        self.web_workers = buffer_read(_buffer, buffer_f64);

        // field: tasks, type: Float64
        self.tasks = buffer_read(_buffer, buffer_f64);

        // field: streams, type: Float64
        self.streams = buffer_read(_buffer, buffer_f64);

        // field: dictionaries, type: Float64
        self.dictionaries = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function compress_get_version (no wrapper is required)


// Skipping function compress_library_version (no wrapper is required)


// Skipping function compress_is_ready (no wrapper is required)


// Skipping function compress_last_error_code (no wrapper is required)


// Skipping function compress_last_error (no wrapper is required)


// Skipping function compress_set_limit (no wrapper is required)


// Skipping function compress_get_limit (no wrapper is required)


// Skipping function compress_level_min (no wrapper is required)


// Skipping function compress_level_max (no wrapper is required)


// Skipping function compress_level_default (no wrapper is required)


// Skipping function compress_bound (no wrapper is required)


/**
 * @returns {Struct.CompressState}
 */
function compress_get_state()
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __compress_get_state(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __CompressState_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function compress_set_threads (no wrapper is required)


// Skipping function compress_set_frame_budget (no wrapper is required)


// Skipping function compress_shutdown (no wrapper is required)


// Skipping function compress_dictionary_get_id (no wrapper is required)


// Skipping function compress_dictionary_get_size (no wrapper is required)


// Skipping function compress_dictionary_destroy (no wrapper is required)


// Skipping function compress_stream_available (no wrapper is required)


// Skipping function compress_stream_flush (no wrapper is required)


// Skipping function compress_stream_finish (no wrapper is required)


// Skipping function compress_stream_is_finished (no wrapper is required)


// Skipping function compress_stream_total_in (no wrapper is required)


// Skipping function compress_stream_total_out (no wrapper is required)


// Skipping function compress_stream_destroy (no wrapper is required)


// Skipping function compress_task_get_status (no wrapper is required)


// Skipping function compress_task_is_finished (no wrapper is required)


// Skipping function compress_task_get_progress (no wrapper is required)


// Skipping function compress_task_cancel (no wrapper is required)


// Skipping function compress_task_destroy (no wrapper is required)


// Skipping function compress_task_wait (no wrapper is required)


// Skipping function __compress_frame (no wrapper is required)


// Skipping function __compress_set_save_area (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _format
 * @param {Real} _level
 * @param {Real} _dictionary
 * @param {Bool} _checksum
 * @returns {Real}
 */
function __compress_hold_packed(_buffer, _offset, _size, _format, _level, _dictionary, _checksum)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _checksum, type: Bool
    if (!is_bool(_checksum)) show_error($"{_GMFUNCTION_} :: _checksum expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _checksum);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_hold_packed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _limit
 * @param {Real} _dictionary
 * @returns {Real}
 */
function __compress_hold_unpacked(_buffer, _offset, _size, _limit, _dictionary)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _limit, type: Float64
    if (!is_numeric(_limit)) show_error($"{_GMFUNCTION_} :: _limit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _limit);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_hold_unpacked(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __compress_hold_dictionary (no wrapper is required)


// Skipping function __compress_hold_task (no wrapper is required)


/**
 * @param {Id.Buffer} _destination
 * @returns {Real}
 */
function __compress_held_read(_destination)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    __GMCompress_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____compress_held_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _format
 * @param {Real} _level
 * @param {Real} _dictionary
 * @param {Bool} _checksum
 * @returns {Real}
 */
function __compress_into(_buffer, _offset, _size, _destination, _destination_offset, _format, _level, _dictionary, _checksum)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _checksum, type: Bool
    if (!is_bool(_checksum)) show_error($"{_GMFUNCTION_} :: _checksum expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _checksum);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    __GMCompress_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____compress_into(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _dictionary
 * @returns {Real}
 */
function __compress_unpack_into(_buffer, _offset, _size, _destination, _destination_offset, _dictionary)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    __GMCompress_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____compress_unpack_into(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _format
 * @param {Real} _level
 * @param {Real} _dictionary
 * @returns {Real}
 */
function __compress_packet_pack(_buffer, _offset, _size, _destination, _destination_offset, _format, _level, _dictionary)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    __GMCompress_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____compress_packet_pack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _destination
 * @param {Real} _destination_offset
 * @param {Real} _dictionary
 * @returns {Real}
 */
function __compress_packet_unpack(_buffer, _offset, _size, _destination, _destination_offset, _dictionary)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _destination_offset, type: Float64
    if (!is_numeric(_destination_offset)) show_error($"{_GMFUNCTION_} :: _destination_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _destination_offset);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    __GMCompress_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____compress_packet_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Struct.CompressInfo}
 */
function __compress_inspect(_buffer, _offset, _size)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_inspect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __CompressInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _kind
 * @returns {String}
 */
function __compress_checksum(_buffer, _offset, _size, _kind)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _kind, type: Float64
    if (!is_numeric(_kind)) show_error($"{_GMFUNCTION_} :: _kind expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _kind);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_checksum(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __compress_dictionary_load(_buffer, _offset, _size)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_dictionary_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Array[Real]} _sizes
 * @param {Real} _max_size
 * @param {Real} _level
 * @returns {Real}
 */
function __compress_dictionary_train(_buffer, _sizes, _max_size, _level)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _sizes, type: Float64[]
    if (!is_array(_sizes)) show_error($"{_GMFUNCTION_} :: _sizes expected array", true);
    var __length__ = array_length(_sizes);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_sizes[_i])) show_error($"{_GMFUNCTION_} :: _sizes[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _sizes[_i]);
    }

    // param: _max_size, type: Float64
    if (!is_numeric(_max_size)) show_error($"{_GMFUNCTION_} :: _max_size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _max_size);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_dictionary_train(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __compress_stream_pack (no wrapper is required)


// Skipping function __compress_stream_unpack (no wrapper is required)


/**
 * @param {Real} _stream
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __compress_stream_write(_stream, _buffer, _offset, _size)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _stream, type: Float64
    if (!is_numeric(_stream)) show_error($"{_GMFUNCTION_} :: _stream expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _stream);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_stream_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _stream
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __compress_stream_read(_stream, _buffer, _offset, _size)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _stream, type: Float64
    if (!is_numeric(_stream)) show_error($"{_GMFUNCTION_} :: _stream expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _stream);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_stream_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _format
 * @param {Real} _level
 * @param {Real} _dictionary
 * @param {Bool} _checksum
 * @param {Function} _callback
 * @returns {Real}
 */
function __compress_task_pack(_buffer, _offset, _size, _format, _level, _dictionary, _checksum, _callback)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMCompress_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _checksum, type: Bool
    if (!is_bool(_checksum)) show_error($"{_GMFUNCTION_} :: _checksum expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _checksum);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_task_pack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _limit
 * @param {Real} _dictionary
 * @param {Function} _callback
 * @returns {Real}
 */
function __compress_task_unpack(_buffer, _offset, _size, _limit, _dictionary, _callback)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMCompress_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _limit, type: Float64
    if (!is_numeric(_limit)) show_error($"{_GMFUNCTION_} :: _limit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _limit);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_task_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _source
 * @param {String} _destination
 * @param {Real} _format
 * @param {Real} _level
 * @param {Real} _dictionary
 * @param {Bool} _checksum
 * @param {Function} _callback
 * @returns {Real}
 */
function __compress_task_file_pack(_source, _destination, _format, _level, _dictionary, _checksum, _callback)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMCompress_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    // param: _destination, type: String
    if (!is_string(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_destination));
    buffer_write(__args_buffer__, buffer_string, _destination);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _checksum, type: Bool
    if (!is_bool(_checksum)) show_error($"{_GMFUNCTION_} :: _checksum expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _checksum);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = ____compress_task_file_pack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _source
 * @param {String} _destination
 * @param {Real} _limit
 * @param {Real} _dictionary
 * @param {Function} _callback
 * @returns {Real}
 */
function __compress_task_file_unpack(_source, _destination, _limit, _dictionary, _callback)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMCompress_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    // param: _destination, type: String
    if (!is_string(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_destination));
    buffer_write(__args_buffer__, buffer_string, _destination);

    // param: _limit, type: Float64
    if (!is_numeric(_limit)) show_error($"{_GMFUNCTION_} :: _limit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _limit);

    // param: _dictionary, type: Float64
    if (!is_numeric(_dictionary)) show_error($"{_GMFUNCTION_} :: _dictionary expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dictionary);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = ____compress_task_file_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Array[Real]} _sizes
 * @param {Real} _max_size
 * @param {Real} _level
 * @param {Function} _callback
 * @returns {Real}
 */
function __compress_task_train(_buffer, _sizes, _max_size, _level, _callback)
{
    var __available__ = __GMCompress_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMCompress_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _sizes, type: Float64[]
    if (!is_array(_sizes)) show_error($"{_GMFUNCTION_} :: _sizes expected array", true);
    var __length__ = array_length(_sizes);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_sizes[_i])) show_error($"{_GMFUNCTION_} :: _sizes[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _sizes[_i]);
    }

    // param: _max_size, type: Float64
    if (!is_numeric(_max_size)) show_error($"{_GMFUNCTION_} :: _max_size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _max_size);

    // param: _level, type: Float64
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _level);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    __GMCompress_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____compress_task_train(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __compress_task_dictionary (no wrapper is required)


// Skipping function __compress_task_kind (no wrapper is required)


// Skipping function __compress_task_error_code (no wrapper is required)


// Skipping function __compress_task_error (no wrapper is required)


// Skipping function __compress_task_bytes (no wrapper is required)


/// @ignore
function __GMCompress_get_decoders()
{
    static __decoders__ = [
        __CompressInfo_decode,
        __CompressState_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMCompress_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMCompress_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMCompress_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMCompress_is_available()
{
    static __available__ = extension_exists("GMCompress");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export CompressFormat, CompressError, CompressStatus, CompressChecksum, CompressInfo, CompressState, compress_get_state, __compress_hold_packed, __compress_hold_unpacked, __compress_held_read, __compress_into, __compress_unpack_into, __compress_packet_pack, __compress_packet_unpack, __compress_inspect, __compress_checksum, __compress_dictionary_load, __compress_dictionary_train, __compress_stream_write, __compress_stream_read, __compress_task_pack, __compress_task_unpack, __compress_task_file_pack, __compress_task_file_unpack, __compress_task_train
