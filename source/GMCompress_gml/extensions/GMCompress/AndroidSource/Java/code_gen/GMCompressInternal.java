package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMCompressBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMCompressInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMCompress_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMCompress_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMCompress_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMCompress_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__compress_get_version()
    {
        return __EXT_JNI__compress_get_version();
    }
    public String __EXT_NATIVE__compress_library_version(double format)
    {
        return __EXT_JNI__compress_library_version(format);
    }
    public double __EXT_NATIVE__compress_is_ready()
    {
        return __EXT_JNI__compress_is_ready();
    }
    public double __EXT_NATIVE__compress_last_error_code()
    {
        return __EXT_JNI__compress_last_error_code();
    }
    public String __EXT_NATIVE__compress_last_error()
    {
        return __EXT_JNI__compress_last_error();
    }
    public double __EXT_NATIVE__compress_set_limit(double bytes)
    {
        return __EXT_JNI__compress_set_limit(bytes);
    }
    public double __EXT_NATIVE__compress_get_limit()
    {
        return __EXT_JNI__compress_get_limit();
    }
    public double __EXT_NATIVE__compress_level_min(double format)
    {
        return __EXT_JNI__compress_level_min(format);
    }
    public double __EXT_NATIVE__compress_level_max(double format)
    {
        return __EXT_JNI__compress_level_max(format);
    }
    public double __EXT_NATIVE__compress_level_default(double format)
    {
        return __EXT_JNI__compress_level_default(format);
    }
    public double __EXT_NATIVE__compress_bound(double format, double size)
    {
        return __EXT_JNI__compress_bound(format, size);
    }
    public double __EXT_NATIVE__compress_get_state(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__compress_get_state(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__compress_set_threads(double count)
    {
        return __EXT_JNI__compress_set_threads(count);
    }
    public double __EXT_NATIVE__compress_set_frame_budget(double milliseconds)
    {
        return __EXT_JNI__compress_set_frame_budget(milliseconds);
    }
    public double __EXT_NATIVE__compress_shutdown()
    {
        return __EXT_JNI__compress_shutdown();
    }
    public double __EXT_NATIVE__compress_dictionary_get_id(double dictionary)
    {
        return __EXT_JNI__compress_dictionary_get_id(dictionary);
    }
    public double __EXT_NATIVE__compress_dictionary_get_size(double dictionary)
    {
        return __EXT_JNI__compress_dictionary_get_size(dictionary);
    }
    public double __EXT_NATIVE__compress_dictionary_destroy(double dictionary)
    {
        return __EXT_JNI__compress_dictionary_destroy(dictionary);
    }
    public double __EXT_NATIVE__compress_stream_available(double stream)
    {
        return __EXT_JNI__compress_stream_available(stream);
    }
    public double __EXT_NATIVE__compress_stream_flush(double stream)
    {
        return __EXT_JNI__compress_stream_flush(stream);
    }
    public double __EXT_NATIVE__compress_stream_finish(double stream)
    {
        return __EXT_JNI__compress_stream_finish(stream);
    }
    public double __EXT_NATIVE__compress_stream_is_finished(double stream)
    {
        return __EXT_JNI__compress_stream_is_finished(stream);
    }
    public double __EXT_NATIVE__compress_stream_total_in(double stream)
    {
        return __EXT_JNI__compress_stream_total_in(stream);
    }
    public double __EXT_NATIVE__compress_stream_total_out(double stream)
    {
        return __EXT_JNI__compress_stream_total_out(stream);
    }
    public double __EXT_NATIVE__compress_stream_destroy(double stream)
    {
        return __EXT_JNI__compress_stream_destroy(stream);
    }
    public double __EXT_NATIVE__compress_task_get_status(double task)
    {
        return __EXT_JNI__compress_task_get_status(task);
    }
    public double __EXT_NATIVE__compress_task_is_finished(double task)
    {
        return __EXT_JNI__compress_task_is_finished(task);
    }
    public double __EXT_NATIVE__compress_task_get_progress(double task)
    {
        return __EXT_JNI__compress_task_get_progress(task);
    }
    public double __EXT_NATIVE__compress_task_cancel(double task)
    {
        return __EXT_JNI__compress_task_cancel(task);
    }
    public double __EXT_NATIVE__compress_task_destroy(double task)
    {
        return __EXT_JNI__compress_task_destroy(task);
    }
    public double __EXT_NATIVE__compress_task_wait(double task, double milliseconds)
    {
        return __EXT_JNI__compress_task_wait(task, milliseconds);
    }
    public double __EXT_NATIVE____compress_frame()
    {
        return __EXT_JNI____compress_frame();
    }
    public double __EXT_NATIVE____compress_set_save_area(String path)
    {
        return __EXT_JNI____compress_set_save_area(path);
    }
    public double __EXT_NATIVE____compress_hold_packed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_hold_packed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_hold_unpacked(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_hold_unpacked(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_hold_dictionary(double dictionary)
    {
        return __EXT_JNI____compress_hold_dictionary(dictionary);
    }
    public double __EXT_NATIVE____compress_hold_task(double task)
    {
        return __EXT_JNI____compress_hold_task(task);
    }
    public double __EXT_NATIVE____compress_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_held_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_into(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_into(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_unpack_into(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_unpack_into(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_packet_pack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_packet_pack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_packet_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_packet_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_inspect(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____compress_inspect(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE____compress_checksum(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_checksum(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_dictionary_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_dictionary_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_dictionary_train(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_dictionary_train(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_stream_pack(double format, double level, double dictionary, double checksum, double total)
    {
        return __EXT_JNI____compress_stream_pack(format, level, dictionary, checksum, total);
    }
    public double __EXT_NATIVE____compress_stream_unpack(double limit, double dictionary)
    {
        return __EXT_JNI____compress_stream_unpack(limit, dictionary);
    }
    public double __EXT_NATIVE____compress_stream_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_stream_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_stream_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_stream_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_pack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_task_pack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_task_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_file_pack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_task_file_pack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_file_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_task_file_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_train(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____compress_task_train(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____compress_task_dictionary(double task)
    {
        return __EXT_JNI____compress_task_dictionary(task);
    }
    public double __EXT_NATIVE____compress_task_kind(double task)
    {
        return __EXT_JNI____compress_task_kind(task);
    }
    public double __EXT_NATIVE____compress_task_error_code(double task)
    {
        return __EXT_JNI____compress_task_error_code(task);
    }
    public String __EXT_NATIVE____compress_task_error(double task)
    {
        return __EXT_JNI____compress_task_error(task);
    }
    public double __EXT_NATIVE____compress_task_bytes(double task, double out)
    {
        return __EXT_JNI____compress_task_bytes(task, out);
    }
}