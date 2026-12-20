// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMCompressInternal : NSObject
- (char*)__EXT_NATIVE__compress_get_version;
- (char*)__EXT_NATIVE__compress_library_version:(double)format;
- (double)__EXT_NATIVE__compress_is_ready;
- (double)__EXT_NATIVE__compress_last_error_code;
- (char*)__EXT_NATIVE__compress_last_error;
- (double)__EXT_NATIVE__compress_set_limit:(double)bytes;
- (double)__EXT_NATIVE__compress_get_limit;
- (double)__EXT_NATIVE__compress_level_min:(double)format;
- (double)__EXT_NATIVE__compress_level_max:(double)format;
- (double)__EXT_NATIVE__compress_level_default:(double)format;
- (double)__EXT_NATIVE__compress_bound:(double)format arg1:(double)size;
- (double)__EXT_NATIVE__compress_get_state:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__compress_set_threads:(double)count;
- (double)__EXT_NATIVE__compress_set_frame_budget:(double)milliseconds;
- (double)__EXT_NATIVE__compress_shutdown;
- (double)__EXT_NATIVE__compress_dictionary_get_id:(double)dictionary;
- (double)__EXT_NATIVE__compress_dictionary_get_size:(double)dictionary;
- (double)__EXT_NATIVE__compress_dictionary_destroy:(double)dictionary;
- (double)__EXT_NATIVE__compress_stream_available:(double)stream;
- (double)__EXT_NATIVE__compress_stream_flush:(double)stream;
- (double)__EXT_NATIVE__compress_stream_finish:(double)stream;
- (double)__EXT_NATIVE__compress_stream_is_finished:(double)stream;
- (double)__EXT_NATIVE__compress_stream_total_in:(double)stream;
- (double)__EXT_NATIVE__compress_stream_total_out:(double)stream;
- (double)__EXT_NATIVE__compress_stream_destroy:(double)stream;
- (double)__EXT_NATIVE__compress_task_get_status:(double)task;
- (double)__EXT_NATIVE__compress_task_is_finished:(double)task;
- (double)__EXT_NATIVE__compress_task_get_progress:(double)task;
- (double)__EXT_NATIVE__compress_task_cancel:(double)task;
- (double)__EXT_NATIVE__compress_task_destroy:(double)task;
- (double)__EXT_NATIVE__compress_task_wait:(double)task arg1:(double)milliseconds;
- (double)__EXT_NATIVE____compress_frame;
- (double)__EXT_NATIVE____compress_set_save_area:(char*)path;
- (double)__EXT_NATIVE____compress_hold_packed:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_hold_unpacked:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_hold_dictionary:(double)dictionary;
- (double)__EXT_NATIVE____compress_hold_task:(double)task;
- (double)__EXT_NATIVE____compress_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_into:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_unpack_into:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_packet_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_packet_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_inspect:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE____compress_checksum:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_dictionary_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_dictionary_train:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_stream_pack:(double)format arg1:(double)level arg2:(double)dictionary arg3:(double)checksum arg4:(double)total;
- (double)__EXT_NATIVE____compress_stream_unpack:(double)limit arg1:(double)dictionary;
- (double)__EXT_NATIVE____compress_stream_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_stream_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_file_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_file_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_train:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____compress_task_dictionary:(double)task;
- (double)__EXT_NATIVE____compress_task_kind:(double)task;
- (double)__EXT_NATIVE____compress_task_error_code:(double)task;
- (char*)__EXT_NATIVE____compress_task_error:(double)task;
- (double)__EXT_NATIVE____compress_task_bytes:(double)task arg1:(double)out;
- (double)__EXT_NATIVE__GMCompress_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMCompress_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

