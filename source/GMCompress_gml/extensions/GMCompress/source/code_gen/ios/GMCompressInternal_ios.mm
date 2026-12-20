// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMCompressInternal_ios.h"
#import "native/GMCompressInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMCompressInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMCompressInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__compress_get_version
{
    return __EXT_NATIVE__compress_get_version();
}
- (char*)__EXT_NATIVE__compress_library_version:(double)format
{
    return __EXT_NATIVE__compress_library_version(format);
}
- (double)__EXT_NATIVE__compress_is_ready
{
    return __EXT_NATIVE__compress_is_ready();
}
- (double)__EXT_NATIVE__compress_last_error_code
{
    return __EXT_NATIVE__compress_last_error_code();
}
- (char*)__EXT_NATIVE__compress_last_error
{
    return __EXT_NATIVE__compress_last_error();
}
- (double)__EXT_NATIVE__compress_set_limit:(double)bytes
{
    return __EXT_NATIVE__compress_set_limit(bytes);
}
- (double)__EXT_NATIVE__compress_get_limit
{
    return __EXT_NATIVE__compress_get_limit();
}
- (double)__EXT_NATIVE__compress_level_min:(double)format
{
    return __EXT_NATIVE__compress_level_min(format);
}
- (double)__EXT_NATIVE__compress_level_max:(double)format
{
    return __EXT_NATIVE__compress_level_max(format);
}
- (double)__EXT_NATIVE__compress_level_default:(double)format
{
    return __EXT_NATIVE__compress_level_default(format);
}
- (double)__EXT_NATIVE__compress_bound:(double)format arg1:(double)size
{
    return __EXT_NATIVE__compress_bound(format, size);
}
- (double)__EXT_NATIVE__compress_get_state:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__compress_get_state(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__compress_set_threads:(double)count
{
    return __EXT_NATIVE__compress_set_threads(count);
}
- (double)__EXT_NATIVE__compress_set_frame_budget:(double)milliseconds
{
    return __EXT_NATIVE__compress_set_frame_budget(milliseconds);
}
- (double)__EXT_NATIVE__compress_shutdown
{
    return __EXT_NATIVE__compress_shutdown();
}
- (double)__EXT_NATIVE__compress_dictionary_get_id:(double)dictionary
{
    return __EXT_NATIVE__compress_dictionary_get_id(dictionary);
}
- (double)__EXT_NATIVE__compress_dictionary_get_size:(double)dictionary
{
    return __EXT_NATIVE__compress_dictionary_get_size(dictionary);
}
- (double)__EXT_NATIVE__compress_dictionary_destroy:(double)dictionary
{
    return __EXT_NATIVE__compress_dictionary_destroy(dictionary);
}
- (double)__EXT_NATIVE__compress_stream_available:(double)stream
{
    return __EXT_NATIVE__compress_stream_available(stream);
}
- (double)__EXT_NATIVE__compress_stream_flush:(double)stream
{
    return __EXT_NATIVE__compress_stream_flush(stream);
}
- (double)__EXT_NATIVE__compress_stream_finish:(double)stream
{
    return __EXT_NATIVE__compress_stream_finish(stream);
}
- (double)__EXT_NATIVE__compress_stream_is_finished:(double)stream
{
    return __EXT_NATIVE__compress_stream_is_finished(stream);
}
- (double)__EXT_NATIVE__compress_stream_total_in:(double)stream
{
    return __EXT_NATIVE__compress_stream_total_in(stream);
}
- (double)__EXT_NATIVE__compress_stream_total_out:(double)stream
{
    return __EXT_NATIVE__compress_stream_total_out(stream);
}
- (double)__EXT_NATIVE__compress_stream_destroy:(double)stream
{
    return __EXT_NATIVE__compress_stream_destroy(stream);
}
- (double)__EXT_NATIVE__compress_task_get_status:(double)task
{
    return __EXT_NATIVE__compress_task_get_status(task);
}
- (double)__EXT_NATIVE__compress_task_is_finished:(double)task
{
    return __EXT_NATIVE__compress_task_is_finished(task);
}
- (double)__EXT_NATIVE__compress_task_get_progress:(double)task
{
    return __EXT_NATIVE__compress_task_get_progress(task);
}
- (double)__EXT_NATIVE__compress_task_cancel:(double)task
{
    return __EXT_NATIVE__compress_task_cancel(task);
}
- (double)__EXT_NATIVE__compress_task_destroy:(double)task
{
    return __EXT_NATIVE__compress_task_destroy(task);
}
- (double)__EXT_NATIVE__compress_task_wait:(double)task arg1:(double)milliseconds
{
    return __EXT_NATIVE__compress_task_wait(task, milliseconds);
}
- (double)__EXT_NATIVE____compress_frame
{
    return __EXT_NATIVE____compress_frame();
}
- (double)__EXT_NATIVE____compress_set_save_area:(char*)path
{
    return __EXT_NATIVE____compress_set_save_area(path);
}
- (double)__EXT_NATIVE____compress_hold_packed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_hold_packed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_hold_unpacked:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_hold_unpacked(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_hold_dictionary:(double)dictionary
{
    return __EXT_NATIVE____compress_hold_dictionary(dictionary);
}
- (double)__EXT_NATIVE____compress_hold_task:(double)task
{
    return __EXT_NATIVE____compress_hold_task(task);
}
- (double)__EXT_NATIVE____compress_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_held_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_into:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_into(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_unpack_into:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_unpack_into(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_packet_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_packet_pack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_packet_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_packet_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_inspect:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE____compress_inspect(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE____compress_checksum:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_checksum(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_dictionary_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_dictionary_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_dictionary_train:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_dictionary_train(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_stream_pack:(double)format arg1:(double)level arg2:(double)dictionary arg3:(double)checksum arg4:(double)total
{
    return __EXT_NATIVE____compress_stream_pack(format, level, dictionary, checksum, total);
}
- (double)__EXT_NATIVE____compress_stream_unpack:(double)limit arg1:(double)dictionary
{
    return __EXT_NATIVE____compress_stream_unpack(limit, dictionary);
}
- (double)__EXT_NATIVE____compress_stream_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_stream_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_stream_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_stream_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_task_pack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_task_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_file_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_task_file_pack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_file_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_task_file_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_train:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____compress_task_train(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____compress_task_dictionary:(double)task
{
    return __EXT_NATIVE____compress_task_dictionary(task);
}
- (double)__EXT_NATIVE____compress_task_kind:(double)task
{
    return __EXT_NATIVE____compress_task_kind(task);
}
- (double)__EXT_NATIVE____compress_task_error_code:(double)task
{
    return __EXT_NATIVE____compress_task_error_code(task);
}
- (char*)__EXT_NATIVE____compress_task_error:(double)task
{
    return __EXT_NATIVE____compress_task_error(task);
}
- (double)__EXT_NATIVE____compress_task_bytes:(double)task arg1:(double)out
{
    return __EXT_NATIVE____compress_task_bytes(task, out);
}
- (double)__EXT_NATIVE__GMCompress_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMCompress_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMCompress_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMCompress_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

