package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMCompressBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMCompress");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMCompress_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMCompress_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__compress_get_version();
    public static native String __EXT_JNI__compress_library_version(double format);
    public static native double __EXT_JNI__compress_is_ready();
    public static native double __EXT_JNI__compress_last_error_code();
    public static native String __EXT_JNI__compress_last_error();
    public static native double __EXT_JNI__compress_set_limit(double bytes);
    public static native double __EXT_JNI__compress_get_limit();
    public static native double __EXT_JNI__compress_level_min(double format);
    public static native double __EXT_JNI__compress_level_max(double format);
    public static native double __EXT_JNI__compress_level_default(double format);
    public static native double __EXT_JNI__compress_bound(double format, double size);
    public static native double __EXT_JNI__compress_get_state(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__compress_set_threads(double count);
    public static native double __EXT_JNI__compress_set_frame_budget(double milliseconds);
    public static native double __EXT_JNI__compress_shutdown();
    public static native double __EXT_JNI__compress_dictionary_get_id(double dictionary);
    public static native double __EXT_JNI__compress_dictionary_get_size(double dictionary);
    public static native double __EXT_JNI__compress_dictionary_destroy(double dictionary);
    public static native double __EXT_JNI__compress_stream_available(double stream);
    public static native double __EXT_JNI__compress_stream_flush(double stream);
    public static native double __EXT_JNI__compress_stream_finish(double stream);
    public static native double __EXT_JNI__compress_stream_is_finished(double stream);
    public static native double __EXT_JNI__compress_stream_total_in(double stream);
    public static native double __EXT_JNI__compress_stream_total_out(double stream);
    public static native double __EXT_JNI__compress_stream_destroy(double stream);
    public static native double __EXT_JNI__compress_task_get_status(double task);
    public static native double __EXT_JNI__compress_task_is_finished(double task);
    public static native double __EXT_JNI__compress_task_get_progress(double task);
    public static native double __EXT_JNI__compress_task_cancel(double task);
    public static native double __EXT_JNI__compress_task_destroy(double task);
    public static native double __EXT_JNI__compress_task_wait(double task, double milliseconds);
    public static native double __EXT_JNI____compress_frame();
    public static native double __EXT_JNI____compress_set_save_area(String path);
    public static native double __EXT_JNI____compress_hold_packed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_hold_unpacked(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_hold_dictionary(double dictionary);
    public static native double __EXT_JNI____compress_hold_task(double task);
    public static native double __EXT_JNI____compress_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_into(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_unpack_into(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_packet_pack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_packet_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_inspect(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI____compress_checksum(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_dictionary_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_dictionary_train(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_stream_pack(double format, double level, double dictionary, double checksum, double total);
    public static native double __EXT_JNI____compress_stream_unpack(double limit, double dictionary);
    public static native double __EXT_JNI____compress_stream_write(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_stream_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_pack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_file_pack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_file_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_train(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____compress_task_dictionary(double task);
    public static native double __EXT_JNI____compress_task_kind(double task);
    public static native double __EXT_JNI____compress_task_error_code(double task);
    public static native String __EXT_JNI____compress_task_error(double task);
    public static native double __EXT_JNI____compress_task_bytes(double task, double out);
}