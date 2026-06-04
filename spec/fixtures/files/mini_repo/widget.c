static VALUE
widget_size(VALUE self)
{
    return INT2FIX(1);
}

void
Init_Widget(void)
{
    rb_cWidget = rb_define_class("Widget", rb_cObject);
    rb_define_method(rb_cWidget, "size", widget_size, 0);
}
