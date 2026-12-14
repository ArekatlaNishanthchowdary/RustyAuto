mod port;
use std::ffi::c_void;
type Env = *mut c_void;
type Object = *mut c_void;
#[no_mangle]
pub extern "system" fn Java_com_andrerinas_openheadunit_aap_RustFraming_nativeIsLast(_: Env, _: Object, flags: i32) -> u8 {
    matches!(port::is_last(flags.into()), Ok(true)) as u8
}
#[no_mangle]
pub extern "system" fn Java_com_andrerinas_openheadunit_aap_RustFraming_nativeCarriesTotalLength(_: Env, _: Object, flags: i32) -> u8 {
    matches!(port::carries_total_length(flags.into()), Ok(true)) as u8
}
#[no_mangle]
pub extern "system" fn Java_com_andrerinas_openheadunit_aap_RustFraming_nativeCarriesMessageType(_: Env, _: Object, flags: i32) -> u8 {
    matches!(port::carries_message_type(flags.into()), Ok(true)) as u8
}
#[no_mangle]
pub extern "system" fn Java_com_andrerinas_openheadunit_aap_RustFraming_nativeCompletesMediaData(_: Env, _: Object, ty: i32, flags: i32) -> u8 {
    matches!(port::completes_media_data(ty.into(), flags.into()), Ok(true)) as u8
}
