// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class CompressFormat : std::int32_t
    {
        Zstd = 0,
        Lz4 = 1
    };

    enum class CompressError : std::int32_t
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
    };

    enum class CompressStatus : std::int32_t
    {
        None = 0,
        Waiting = 1,
        Running = 2,
        Done = 3,
        Failed = 4,
        Cancelled = 5
    };

    enum class CompressChecksum : std::int32_t
    {
        XXH32 = 0,
        XXH64 = 1
    };

}


namespace gm_structs
{
    struct CompressInfo;
    struct CompressState;

    struct CompressInfo
    {
        double format;
        double unpacked_size;
        double packed_size;
        bool checksum;
        double dictionary_id;
        double frames;
    };

    struct CompressState
    {
        double threads;
        double web_workers;
        double tasks;
        double streams;
        double dictionaries;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::CompressInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::CompressInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.unpacked_size);
        gm::wire::codec::writeValue(_buf, obj.packed_size);
        gm::wire::codec::writeValue(_buf, obj.checksum);
        gm::wire::codec::writeValue(_buf, obj.dictionary_id);
        gm::wire::codec::writeValue(_buf, obj.frames);
    }

    template<>
    inline gm_structs::CompressInfo readValue<gm_structs::CompressInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::CompressInfo obj;
        obj.format = gm::wire::codec::readValue<double>(_buf);
        obj.unpacked_size = gm::wire::codec::readValue<double>(_buf);
        obj.packed_size = gm::wire::codec::readValue<double>(_buf);
        obj.checksum = gm::wire::codec::readValue<bool>(_buf);
        obj.dictionary_id = gm::wire::codec::readValue<double>(_buf);
        obj.frames = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::CompressState>(gm::byteio::IByteWriter& _buf, const gm_structs::CompressState& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.web_workers);
        gm::wire::codec::writeValue(_buf, obj.tasks);
        gm::wire::codec::writeValue(_buf, obj.streams);
        gm::wire::codec::writeValue(_buf, obj.dictionaries);
    }

    template<>
    inline gm_structs::CompressState readValue<gm_structs::CompressState>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::CompressState obj;
        obj.threads = gm::wire::codec::readValue<double>(_buf);
        obj.web_workers = gm::wire::codec::readValue<double>(_buf);
        obj.tasks = gm::wire::codec::readValue<double>(_buf);
        obj.streams = gm::wire::codec::readValue<double>(_buf);
        obj.dictionaries = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::CompressInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::CompressState>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::string compress_get_version();
std::string compress_library_version(std::int32_t format);
bool compress_is_ready();
std::int32_t compress_last_error_code();
std::string compress_last_error();
std::int32_t compress_set_limit(double bytes);
double compress_get_limit();
std::int32_t compress_level_min(std::int32_t format);
std::int32_t compress_level_max(std::int32_t format);
std::int32_t compress_level_default(std::int32_t format);
double compress_bound(std::int32_t format, double size);
std::optional<gm_structs::CompressState> compress_get_state();
std::int32_t compress_set_threads(std::int32_t count);
std::int32_t compress_set_frame_budget(double milliseconds);
void compress_shutdown();
double compress_dictionary_get_id(double dictionary);
double compress_dictionary_get_size(double dictionary);
std::int32_t compress_dictionary_destroy(double dictionary);
double compress_stream_available(double stream);
std::int32_t compress_stream_flush(double stream);
std::int32_t compress_stream_finish(double stream);
bool compress_stream_is_finished(double stream);
double compress_stream_total_in(double stream);
double compress_stream_total_out(double stream);
std::int32_t compress_stream_destroy(double stream);
std::int32_t compress_task_get_status(double task);
bool compress_task_is_finished(double task);
double compress_task_get_progress(double task);
bool compress_task_cancel(double task);
std::int32_t compress_task_destroy(double task);
bool compress_task_wait(double task, std::int32_t milliseconds);
std::int32_t __compress_frame();
std::int32_t __compress_set_save_area(std::string_view path);
double __compress_hold_packed(gm::wire::GMBuffer buffer, double offset, double size, double format, double level, double dictionary, bool checksum);
double __compress_hold_unpacked(gm::wire::GMBuffer buffer, double offset, double size, double limit, double dictionary);
double __compress_hold_dictionary(double dictionary);
double __compress_hold_task(double task);
std::int32_t __compress_held_read(gm::wire::GMBuffer destination);
double __compress_into(gm::wire::GMBuffer buffer, double offset, double size, gm::wire::GMBuffer destination, double destination_offset, double format, double level, double dictionary, bool checksum);
double __compress_unpack_into(gm::wire::GMBuffer buffer, double offset, double size, gm::wire::GMBuffer destination, double destination_offset, double dictionary);
double __compress_packet_pack(gm::wire::GMBuffer buffer, double offset, double size, gm::wire::GMBuffer destination, double destination_offset, double format, double level, double dictionary);
double __compress_packet_unpack(gm::wire::GMBuffer buffer, double offset, double size, gm::wire::GMBuffer destination, double destination_offset, double dictionary);
std::optional<gm_structs::CompressInfo> __compress_inspect(gm::wire::GMBuffer buffer, double offset, double size);
std::string __compress_checksum(gm::wire::GMBuffer buffer, double offset, double size, double kind);
double __compress_dictionary_load(gm::wire::GMBuffer buffer, double offset, double size);
double __compress_dictionary_train(gm::wire::GMBuffer buffer, const std::vector<double>& sizes, double max_size, double level);
double __compress_stream_pack(double format, double level, double dictionary, bool checksum, double total);
double __compress_stream_unpack(double limit, double dictionary);
double __compress_stream_write(double stream, gm::wire::GMBuffer buffer, double offset, double size);
double __compress_stream_read(double stream, gm::wire::GMBuffer buffer, double offset, double size);
double __compress_task_pack(gm::wire::GMBuffer buffer, double offset, double size, double format, double level, double dictionary, bool checksum, const std::optional<gm::wire::GMFunction>& callback);
double __compress_task_unpack(gm::wire::GMBuffer buffer, double offset, double size, double limit, double dictionary, const std::optional<gm::wire::GMFunction>& callback);
double __compress_task_file_pack(std::string_view source, std::string_view destination, double format, double level, double dictionary, bool checksum, const std::optional<gm::wire::GMFunction>& callback);
double __compress_task_file_unpack(std::string_view source, std::string_view destination, double limit, double dictionary, const std::optional<gm::wire::GMFunction>& callback);
double __compress_task_train(gm::wire::GMBuffer buffer, const std::vector<double>& sizes, double max_size, double level, const std::optional<gm::wire::GMFunction>& callback);
double __compress_task_dictionary(double task);
std::int32_t __compress_task_kind(double task);
std::int32_t __compress_task_error_code(double task);
std::string __compress_task_error(double task);
double __compress_task_bytes(double task, bool out);
