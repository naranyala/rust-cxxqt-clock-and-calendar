//! Optional OS-level behind-window blur (Windows DWM `SetWindowCompositionAttribute`).

#[cfg(windows)]
mod imp {
    use core::ffi::c_void;

    const WCA_ACCENT_POLICY: u32 = 19;
    const ACCENT_DISABLED: u32 = 0;
    const ACCENT_ENABLE_BLURBEHIND: u32 = 3;
    const DWMWA_WINDOW_CORNER_PREFERENCE: u32 = 33;
    const DWMWCP_ROUND: u32 = 2;

    #[repr(C)]
    struct AccentPolicy {
        accent_state: u32,
        accent_flags: u32,
        gradient_color: u32,
        animation_id: u32,
    }

    #[repr(C)]
    struct WindowCompositionAttribData {
        attrib: u32,
        data: *mut c_void,
        size_of_data: usize,
    }

    type SetWindowCompositionAttributeFn =
        unsafe extern "system" fn(isize, *mut WindowCompositionAttribData) -> i32;
    type EnumWindowsProc = unsafe extern "system" fn(isize, isize) -> i32;

    #[link(name = "user32")]
    extern "system" {
        fn EnumWindows(cb: EnumWindowsProc, lparam: isize) -> i32;
        fn GetWindowThreadProcessId(hwnd: isize, lpdw_process_id: *mut u32) -> u32;
        fn IsWindowVisible(hwnd: isize) -> i32;
        fn GetWindowTextLengthW(hwnd: isize) -> i32;
    }

    #[link(name = "kernel32")]
    extern "system" {
        fn GetModuleHandleW(module_name: *const u16) -> isize;
        fn GetProcAddress(module: isize, proc_name: *const u8) -> *const c_void;
    }

    #[link(name = "dwmapi")]
    extern "system" {
        fn DwmSetWindowAttribute(
            hwnd: isize,
            dw_attribute: u32,
            pv_attribute: *const c_void,
            cb_attribute: u32,
        ) -> i32;
    }

    struct EnumState {
        pid: u32,
        enabled: bool,
        set_attrib: SetWindowCompositionAttributeFn,
    }

    unsafe extern "system" fn apply_cb(hwnd: isize, lparam: isize) -> i32 {
        let state = &mut *(lparam as *mut EnumState);
        let mut window_pid: u32 = 0;
        GetWindowThreadProcessId(hwnd, &mut window_pid);
        if window_pid == state.pid && IsWindowVisible(hwnd) != 0 && GetWindowTextLengthW(hwnd) > 0 {
            let mut policy = AccentPolicy {
                accent_state: if state.enabled {
                    ACCENT_ENABLE_BLURBEHIND
                } else {
                    ACCENT_DISABLED
                },
                accent_flags: 0,
                gradient_color: 0,
                animation_id: 0,
            };
            let mut data = WindowCompositionAttribData {
                attrib: WCA_ACCENT_POLICY,
                data: (&mut policy as *mut AccentPolicy).cast::<c_void>(),
                size_of_data: core::mem::size_of::<AccentPolicy>(),
            };
            (state.set_attrib)(hwnd, &mut data);

            // Best-effort native rounded corners on Windows 11 (ignored on older builds).
            let corner_pref: u32 = DWMWCP_ROUND;
            let _ = DwmSetWindowAttribute(
                hwnd,
                DWMWA_WINDOW_CORNER_PREFERENCE,
                (&corner_pref as *const u32).cast::<c_void>(),
                core::mem::size_of::<u32>() as u32,
            );
        }
        1 // continue enumerating
    }

    pub fn set_blur_enabled(enabled: bool) {
        unsafe {
            let user32: [u16; 11] = [
                b'u' as u16,
                b's' as u16,
                b'e' as u16,
                b'r' as u16,
                b'3' as u16,
                b'2' as u16,
                b'.' as u16,
                b'd' as u16,
                b'l' as u16,
                b'l' as u16,
                0,
            ];
            let module = GetModuleHandleW(user32.as_ptr());
            if module == 0 {
                return;
            }
            let proc = GetProcAddress(module, c"SetWindowCompositionAttribute".as_ptr().cast());
            if proc.is_null() {
                return;
            }
            let set_attrib: SetWindowCompositionAttributeFn = core::mem::transmute(proc);
            let mut state = EnumState {
                pid: std::process::id(),
                enabled,
                set_attrib,
            };
            EnumWindows(apply_cb, (&mut state as *mut EnumState) as isize);
        }
    }
}

#[cfg(not(windows))]
mod imp {
    pub fn set_blur_enabled(_enabled: bool) {}
}

/// Returns whether native behind-window blur is supported on this platform.
pub const fn is_supported() -> bool {
    cfg!(windows)
}

/// Enables or disables native blur behind the application's visible top-level window(s).
pub fn set_blur_enabled(enabled: bool) {
    imp::set_blur_enabled(enabled);
}
