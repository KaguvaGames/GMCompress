// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMCompress_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMCompress_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__compress_get_version();
GMEXPORT char* __EXT_NATIVE__compress_library_version(double format);
GMEXPORT double __EXT_NATIVE__compress_is_ready();
GMEXPORT double __EXT_NATIVE__compress_last_error_code();
GMEXPORT char* __EXT_NATIVE__compress_last_error();
GMEXPORT double __EXT_NATIVE__compress_set_limit(double bytes);
GMEXPORT double __EXT_NATIVE__compress_get_limit();
GMEXPORT double __EXT_NATIVE__compress_level_min(double format);
GMEXPORT double __EXT_NATIVE__compress_level_max(double format);
GMEXPORT double __EXT_NATIVE__compress_level_default(double format);
GMEXPORT double __EXT_NATIVE__compress_bound(double format, double size);
GMEXPORT double __EXT_NATIVE__compress_get_state(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__compress_set_threads(double count);
GMEXPORT double __EXT_NATIVE__compress_set_frame_budget(double milliseconds);
GMEXPORT double __EXT_NATIVE__compress_shutdown();
GMEXPORT double __EXT_NATIVE__compress_dictionary_get_id(double dictionary);
GMEXPORT double __EXT_NATIVE__compress_dictionary_get_size(double dictionary);
GMEXPORT double __EXT_NATIVE__compress_dictionary_destroy(double dictionary);
GMEXPORT double __EXT_NATIVE__compress_stream_available(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_flush(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_finish(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_is_finished(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_total_in(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_total_out(double stream);
GMEXPORT double __EXT_NATIVE__compress_stream_destroy(double stream);
GMEXPORT double __EXT_NATIVE__compress_task_get_status(double task);
GMEXPORT double __EXT_NATIVE__compress_task_is_finished(double task);
GMEXPORT double __EXT_NATIVE__compress_task_get_progress(double task);
GMEXPORT double __EXT_NATIVE__compress_task_cancel(double task);
GMEXPORT double __EXT_NATIVE__compress_task_destroy(double task);
GMEXPORT double __EXT_NATIVE__compress_task_wait(double task, double milliseconds);
GMEXPORT double __EXT_NATIVE____compress_frame();
GMEXPORT double __EXT_NATIVE____compress_set_save_area(char* path);
GMEXPORT double __EXT_NATIVE____compress_hold_packed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_hold_unpacked(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_hold_dictionary(double dictionary);
GMEXPORT double __EXT_NATIVE____compress_hold_task(double task);
GMEXPORT double __EXT_NATIVE____compress_held_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_into(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_unpack_into(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_packet_pack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_packet_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_inspect(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE____compress_checksum(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_dictionary_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_dictionary_train(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_stream_pack(double format, double level, double dictionary, double checksum, double total);
GMEXPORT double __EXT_NATIVE____compress_stream_unpack(double limit, double dictionary);
GMEXPORT double __EXT_NATIVE____compress_stream_write(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_stream_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_pack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_file_pack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_file_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_train(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____compress_task_dictionary(double task);
GMEXPORT double __EXT_NATIVE____compress_task_kind(double task);
GMEXPORT double __EXT_NATIVE____compress_task_error_code(double task);
GMEXPORT char* __EXT_NATIVE____compress_task_error(double task);
GMEXPORT double __EXT_NATIVE____compress_task_bytes(double task, double out);

