#![forbid(unsafe_code)]

pub fn is_last(flags: i64) -> Result<bool, String> {
    Ok(flags & 2 != 0)
}
pub fn carries_total_length(flags: i64) -> Result<bool, String> {
    Ok((flags & 1 != 0) && (flags & 2 == 0))
}
pub fn carries_message_type(flags: i64) -> Result<bool, String> {
    Ok(flags & 1 != 0)
}
pub fn completes_media_data(r#type: i64, flags: i64) -> Result<bool, String> {
    Ok(r#type == 0 && (flags & 2 != 0))
}
