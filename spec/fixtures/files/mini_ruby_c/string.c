/*
 *  call-seq:
 *     str.gsub(pattern, replacement)   -> new_str
 *
 *  Returns a copy of +str+ with all occurrences replaced.
 */
static VALUE
rb_str_gsub(int argc, VALUE *argv, VALUE str)
{
    return str_gsub(argc, argv, str, 0);
}

void
Init_String(void)
{
    rb_cString = rb_define_class("String", rb_cObject);
    rb_define_method(rb_cString, "gsub", rb_str_gsub, -1);
}
