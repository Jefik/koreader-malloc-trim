local _ = require("gettext")
return {
    fullname = _("Malloc trim"),
    description = _([[Returns freed memory to the system after dictionary lookups and when closing a book. Prevents out-of-memory crashes on devices with little RAM (glibc only).]]),
}
