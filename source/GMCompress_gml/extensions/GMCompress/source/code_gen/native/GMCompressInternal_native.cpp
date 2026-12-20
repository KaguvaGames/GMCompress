// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMCompressInternal_native.h"
#include "GMCompressInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMCompress_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMCompress_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__compress_get_version()
{
    static std::string __result;
    __result = compress_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__compress_library_version(double format)
{
    static std::string __result;
    __result = compress_library_version(static_cast<std::int32_t>(format));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__compress_is_ready()
{
    auto&& __result = compress_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_last_error_code()
{
    auto&& __result = compress_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__compress_last_error()
{
    static std::string __result;
    __result = compress_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__compress_set_limit(double bytes)
{
    auto&& __result = compress_set_limit(static_cast<double>(bytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_get_limit()
{
    auto&& __result = compress_get_limit();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_level_min(double format)
{
    auto&& __result = compress_level_min(static_cast<std::int32_t>(format));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_level_max(double format)
{
    auto&& __result = compress_level_max(static_cast<std::int32_t>(format));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_level_default(double format)
{
    auto&& __result = compress_level_default(static_cast<std::int32_t>(format));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_bound(double format, double size)
{
    auto&& __result = compress_bound(static_cast<std::int32_t>(format), static_cast<double>(size));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_get_state(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = compress_get_state();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct CompressState>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__compress_set_threads(double count)
{
    auto&& __result = compress_set_threads(static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_set_frame_budget(double milliseconds)
{
    auto&& __result = compress_set_frame_budget(static_cast<double>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_shutdown()
{
    compress_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__compress_dictionary_get_id(double dictionary)
{
    auto&& __result = compress_dictionary_get_id(static_cast<double>(dictionary));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_dictionary_get_size(double dictionary)
{
    auto&& __result = compress_dictionary_get_size(static_cast<double>(dictionary));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_dictionary_destroy(double dictionary)
{
    auto&& __result = compress_dictionary_destroy(static_cast<double>(dictionary));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_available(double stream)
{
    auto&& __result = compress_stream_available(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_flush(double stream)
{
    auto&& __result = compress_stream_flush(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_finish(double stream)
{
    auto&& __result = compress_stream_finish(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_is_finished(double stream)
{
    auto&& __result = compress_stream_is_finished(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_total_in(double stream)
{
    auto&& __result = compress_stream_total_in(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_total_out(double stream)
{
    auto&& __result = compress_stream_total_out(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_stream_destroy(double stream)
{
    auto&& __result = compress_stream_destroy(static_cast<double>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_get_status(double task)
{
    auto&& __result = compress_task_get_status(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_is_finished(double task)
{
    auto&& __result = compress_task_is_finished(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_get_progress(double task)
{
    auto&& __result = compress_task_get_progress(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_cancel(double task)
{
    auto&& __result = compress_task_cancel(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_destroy(double task)
{
    auto&& __result = compress_task_destroy(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__compress_task_wait(double task, double milliseconds)
{
    auto&& __result = compress_task_wait(static_cast<double>(task), static_cast<std::int32_t>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_frame()
{
    auto&& __result = __compress_frame();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_set_save_area(char* path)
{
    auto&& __result = __compress_set_save_area(path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_hold_packed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: checksum, type: Bool
    bool checksum = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __compress_hold_packed(buffer, offset, size, format, level, dictionary, checksum);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_hold_unpacked(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: limit, type: Float64
    double limit = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_hold_unpacked(buffer, offset, size, limit, dictionary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_hold_dictionary(double dictionary)
{
    auto&& __result = __compress_hold_dictionary(static_cast<double>(dictionary));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_hold_task(double task)
{
    auto&& __result = __compress_hold_task(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_held_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __compress_held_read(destination);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_into(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: checksum, type: Bool
    bool checksum = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __compress_into(buffer, offset, size, destination, destination_offset, format, level, dictionary, checksum);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_unpack_into(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_unpack_into(buffer, offset, size, destination, destination_offset, dictionary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_packet_pack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_packet_pack(buffer, offset, size, destination, destination_offset, format, level, dictionary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_packet_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: destination_offset, type: Float64
    double destination_offset = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_packet_unpack(buffer, offset, size, destination, destination_offset, dictionary);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_inspect(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_inspect(buffer, offset, size);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct CompressInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE____compress_checksum(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: kind, type: Float64
    double kind = gm::wire::codec::readValue<double>(__br);

    static std::string __result;
    __result = __compress_checksum(buffer, offset, size, kind);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____compress_dictionary_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_dictionary_load(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_dictionary_train(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: sizes, type: Float64[]
    std::vector<double> sizes = gm::wire::codec::readVector<double>(__br);

    // field: max_size, type: Float64
    double max_size = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_dictionary_train(buffer, sizes, max_size, level);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_stream_pack(double format, double level, double dictionary, double checksum, double total)
{
    auto&& __result = __compress_stream_pack(static_cast<double>(format), static_cast<double>(level), static_cast<double>(dictionary), static_cast<bool>(checksum), static_cast<double>(total));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_stream_unpack(double limit, double dictionary)
{
    auto&& __result = __compress_stream_unpack(static_cast<double>(limit), static_cast<double>(dictionary));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_stream_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: stream, type: Float64
    double stream = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_stream_write(stream, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_stream_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: stream, type: Float64
    double stream = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __compress_stream_read(stream, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_pack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: checksum, type: Bool
    bool checksum = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = __compress_task_pack(buffer, offset, size, format, level, dictionary, checksum, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: limit, type: Float64
    double limit = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = __compress_task_unpack(buffer, offset, size, limit, dictionary, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_file_pack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    // field: destination, type: String
    std::string_view destination = gm::wire::codec::readValue<std::string_view>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: checksum, type: Bool
    bool checksum = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = __compress_task_file_pack(source, destination, format, level, dictionary, checksum, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_file_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    // field: destination, type: String
    std::string_view destination = gm::wire::codec::readValue<std::string_view>(__br);

    // field: limit, type: Float64
    double limit = gm::wire::codec::readValue<double>(__br);

    // field: dictionary, type: Float64
    double dictionary = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = __compress_task_file_unpack(source, destination, limit, dictionary, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_train(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: sizes, type: Float64[]
    std::vector<double> sizes = gm::wire::codec::readVector<double>(__br);

    // field: max_size, type: Float64
    double max_size = gm::wire::codec::readValue<double>(__br);

    // field: level, type: Float64
    double level = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = __compress_task_train(buffer, sizes, max_size, level, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_dictionary(double task)
{
    auto&& __result = __compress_task_dictionary(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_kind(double task)
{
    auto&& __result = __compress_task_kind(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____compress_task_error_code(double task)
{
    auto&& __result = __compress_task_error_code(static_cast<double>(task));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____compress_task_error(double task)
{
    static std::string __result;
    __result = __compress_task_error(static_cast<double>(task));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____compress_task_bytes(double task, double out)
{
    auto&& __result = __compress_task_bytes(static_cast<double>(task), static_cast<bool>(out));
    return static_cast<double>(__result);
}

