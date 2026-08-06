// Assembly Tic-Tac-Toe
// Native macOS arm64 AppKit application, implemented entirely in assembly.
//
// The program creates its NSApplication, NSWindow, delegate, and custom NSView
// at runtime.  AppKit calls the assembly implementations of drawRect: and
// mouseDown: directly.

.section __TEXT,__text,regular,pure_instructions
.p2align 2

.macro LOAD_ADDR reg, symbol
    adrp    \reg, \symbol@PAGE
    add     \reg, \reg, \symbol@PAGEOFF
.endmacro

// Register an Objective-C selector.  The selector is returned in x0.
.macro GET_SEL string_label
    LOAD_ADDR x0, \string_label
    bl      _sel_registerName
.endmacro

.globl _main
_main:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]

    // NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    LOAD_ADDR x0, L_class_autorelease_pool
    bl      _objc_getClass
    mov     x19, x0
    GET_SEL L_sel_alloc
    mov     x1, x0
    mov     x0, x19
    bl      _objc_msgSend
    mov     x19, x0
    GET_SEL L_sel_init
    mov     x1, x0
    mov     x0, x19
    bl      _objc_msgSend
    mov     x19, x0                    // pool

    // NSApplication *app = [NSApplication sharedApplication];
    LOAD_ADDR x0, L_class_application
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_shared_application
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x20, x0                    // app

    // Make this command-line-created process a normal foreground GUI app.
    GET_SEL L_sel_set_activation_policy
    mov     x1, x0
    mov     x0, x20
    mov     x2, #0                     // NSApplicationActivationPolicyRegular
    bl      _objc_msgSend

    // Create an NSObject subclass for the application delegate.
    LOAD_ADDR x0, L_class_nsobject
    bl      _objc_getClass
    LOAD_ADDR x1, L_delegate_class_name
    mov     x2, #0
    bl      _objc_allocateClassPair
    mov     x21, x0

    GET_SEL L_sel_should_terminate_after_last_window
    mov     x1, x0
    LOAD_ADDR x2, _app_should_terminate_after_last_window
    LOAD_ADDR x3, L_type_bool_object
    mov     x0, x21
    bl      _class_addMethod

    mov     x0, x21
    bl      _objc_registerClassPair

    // id delegate = [AssemblyAppDelegate new];
    GET_SEL L_sel_new
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend
    mov     x21, x0

    GET_SEL L_sel_set_delegate
    mov     x1, x0
    mov     x0, x20
    mov     x2, x21
    bl      _objc_msgSend

    // Create the NSView subclass that owns all game behavior.
    LOAD_ADDR x0, L_class_nsview
    bl      _objc_getClass
    LOAD_ADDR x1, L_view_class_name
    mov     x2, #0
    bl      _objc_allocateClassPair
    mov     x22, x0

    GET_SEL L_sel_is_flipped
    mov     x1, x0
    LOAD_ADDR x2, _game_view_is_flipped
    LOAD_ADDR x3, L_type_bool
    mov     x0, x22
    bl      _class_addMethod

    GET_SEL L_sel_accepts_first_responder
    mov     x1, x0
    LOAD_ADDR x2, _game_view_accepts_first_responder
    LOAD_ADDR x3, L_type_bool
    mov     x0, x22
    bl      _class_addMethod

    GET_SEL L_sel_draw_rect
    mov     x1, x0
    LOAD_ADDR x2, _game_view_draw_rect
    LOAD_ADDR x3, L_type_draw_rect
    mov     x0, x22
    bl      _class_addMethod

    GET_SEL L_sel_mouse_down
    mov     x1, x0
    LOAD_ADDR x2, _game_view_mouse_down
    LOAD_ADDR x3, L_type_void_object
    mov     x0, x22
    bl      _class_addMethod

    mov     x0, x22
    bl      _objc_registerClassPair

    // NSWindow *window = [[NSWindow alloc]
    //     initWithContentRect:NSMakeRect(0, 0, 600, 600)
    //     styleMask:(titled | closable | miniaturizable)
    //     backing:NSBackingStoreBuffered defer:NO];
    LOAD_ADDR x0, L_class_nswindow
    bl      _objc_getClass
    mov     x23, x0
    GET_SEL L_sel_alloc
    mov     x1, x0
    mov     x0, x23
    bl      _objc_msgSend
    mov     x23, x0

    GET_SEL L_sel_window_init
    mov     x1, x0
    mov     x0, x23
    fmov    d0, xzr                    // origin x
    fmov    d1, xzr                    // origin y
    LOAD_ADDR x9, L_double_600
    ldr     d2, [x9]
    fmov    d3, d2
    mov     x2, #7                     // titled | closable | miniaturizable
    mov     x3, #2                     // NSBackingStoreBuffered
    mov     x4, #0                     // defer = NO
    bl      _objc_msgSend
    mov     x23, x0                    // window

    GET_SEL L_sel_set_released_when_closed
    mov     x1, x0
    mov     x0, x23
    mov     x2, #0
    bl      _objc_msgSend

    // AssemblyTicTacToeView *view = [[viewClass alloc]
    //     initWithFrame:NSMakeRect(0, 0, 600, 600)];
    GET_SEL L_sel_alloc
    mov     x1, x0
    mov     x0, x22
    bl      _objc_msgSend
    mov     x24, x0

    GET_SEL L_sel_init_with_frame
    mov     x1, x0
    mov     x0, x24
    fmov    d0, xzr
    fmov    d1, xzr
    LOAD_ADDR x9, L_double_600
    ldr     d2, [x9]
    fmov    d3, d2
    bl      _objc_msgSend
    mov     x24, x0                    // view

    GET_SEL L_sel_set_content_view
    mov     x1, x0
    mov     x0, x23
    mov     x2, x24
    bl      _objc_msgSend

    GET_SEL L_sel_set_initial_first_responder
    mov     x1, x0
    mov     x0, x23
    mov     x2, x24
    bl      _objc_msgSend

    // Set the initial turn text in the title bar.
    mov     x0, x24
    bl      _update_window_title

    GET_SEL L_sel_center
    mov     x1, x0
    mov     x0, x23
    bl      _objc_msgSend

    GET_SEL L_sel_make_key_and_order_front
    mov     x1, x0
    mov     x0, x23
    mov     x2, #0
    bl      _objc_msgSend

    GET_SEL L_sel_activate_ignoring_other_apps
    mov     x1, x0
    mov     x0, x20
    mov     x2, #1
    bl      _objc_msgSend

    // Enter AppKit's event loop.  AppKit now calls our assembly methods.
    GET_SEL L_sel_run
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend

    GET_SEL L_sel_drain
    mov     x1, x0
    mov     x0, x19
    bl      _objc_msgSend

    mov     w0, #0
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret


// BOOL -[AssemblyAppDelegate applicationShouldTerminateAfterLastWindowClosed:]
.p2align 2
_app_should_terminate_after_last_window:
    mov     w0, #1
    ret


// BOOL -[AssemblyTicTacToeView isFlipped]
// A flipped view makes y=0 the top edge, which makes board hit-testing natural.
.p2align 2
_game_view_is_flipped:
    mov     w0, #1
    ret


// BOOL -[AssemblyTicTacToeView acceptsFirstResponder]
.p2align 2
_game_view_accepts_first_responder:
    mov     w0, #1
    ret


// void -[AssemblyTicTacToeView drawRect:(NSRect)dirtyRect]
//
// The board occupies (60,60)-(540,540), split into 160-point cells.
.p2align 2
_game_view_draw_rect:
    stp     x29, x30, [sp, #-160]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]
    mov     x19, x0                    // self

    // Fill the view with the adaptive macOS window background color.
    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_window_background_color
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x21, x0
    GET_SEL L_sel_set_fill
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend

    GET_SEL L_sel_bounds
    mov     x1, x0
    mov     x0, x19
    bl      _objc_msgSend              // NSRect returned in d0-d3
    bl      _NSRectFill

    // One bezier path contains all four grid lines.
    LOAD_ADDR x0, L_class_nsbezierpath
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_bezier_path
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x21, x0                    // grid path

    GET_SEL L_sel_set_line_width
    mov     x1, x0
    mov     x0, x21
    LOAD_ADDR x9, L_double_6
    ldr     d0, [x9]
    bl      _objc_msgSend

    GET_SEL L_sel_set_line_cap_style
    mov     x1, x0
    mov     x0, x21
    mov     x2, #1                     // round line caps
    bl      _objc_msgSend

    // Cache selectors used for the eight point operations.
    GET_SEL L_sel_move_to_point
    mov     x22, x0
    GET_SEL L_sel_line_to_point
    mov     x23, x0

    // Vertical line at x=220.
    mov     x0, x21
    mov     x1, x22
    LOAD_ADDR x9, L_double_220
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_60
    ldr     d1, [x9]
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    LOAD_ADDR x9, L_double_220
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_540
    ldr     d1, [x9]
    bl      _objc_msgSend

    // Vertical line at x=380.
    mov     x0, x21
    mov     x1, x22
    LOAD_ADDR x9, L_double_380
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_60
    ldr     d1, [x9]
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    LOAD_ADDR x9, L_double_380
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_540
    ldr     d1, [x9]
    bl      _objc_msgSend

    // Horizontal line at y=220.
    mov     x0, x21
    mov     x1, x22
    LOAD_ADDR x9, L_double_60
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_220
    ldr     d1, [x9]
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    LOAD_ADDR x9, L_double_540
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_220
    ldr     d1, [x9]
    bl      _objc_msgSend

    // Horizontal line at y=380.
    mov     x0, x21
    mov     x1, x22
    LOAD_ADDR x9, L_double_60
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_380
    ldr     d1, [x9]
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    LOAD_ADDR x9, L_double_540
    ldr     d0, [x9]
    LOAD_ADDR x9, L_double_380
    ldr     d1, [x9]
    bl      _objc_msgSend

    // Stroke the grid using the adaptive separator color.
    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_separator_color
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x24, x0
    GET_SEL L_sel_set_stroke
    mov     x1, x0
    mov     x0, x24
    bl      _objc_msgSend
    GET_SEL L_sel_stroke
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend

    // Walk all nine board bytes and draw each occupied cell.
    LOAD_ADDR x25, _board
    mov     w26, #0                    // cell index

L_draw_cell_loop:
    cmp     w26, #9
    b.ge    L_draw_result_overlay
    ldrb    w27, [x25, w26, uxtw]
    cbz     w27, L_draw_next_cell

    // row = index / 3, col = index - row*3
    mov     w9, #3
    udiv    w10, w26, w9
    msub    w11, w10, w9, w26

    // baseX = 60 + col*160; baseY = 60 + row*160
    mov     w12, #160
    madd    w24, w11, w12, wzr
    add     w24, w24, #60
    madd    w28, w10, w12, wzr
    add     w28, w28, #60

    cmp     w27, #1
    b.eq    L_draw_x

    // O: an inset 96x96 oval, stroked in orange.
    LOAD_ADDR x0, L_class_nsbezierpath
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_bezier_path_with_oval
    mov     x1, x0
    mov     x0, x20
    add     w9, w24, #32
    scvtf   d0, w9
    add     w9, w28, #32
    scvtf   d1, w9
    mov     w9, #96
    scvtf   d2, w9
    fmov    d3, d2
    bl      _objc_msgSend
    mov     x21, x0

    GET_SEL L_sel_set_line_width
    mov     x1, x0
    mov     x0, x21
    mov     w9, #12
    scvtf   d0, w9
    bl      _objc_msgSend

    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_system_orange_color
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x20, x0
    GET_SEL L_sel_set_stroke
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend

    GET_SEL L_sel_stroke
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend
    b       L_draw_next_cell

L_draw_x:
    // X: two inset diagonal segments, stroked in blue.
    LOAD_ADDR x0, L_class_nsbezierpath
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_bezier_path
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x21, x0

    GET_SEL L_sel_set_line_width
    mov     x1, x0
    mov     x0, x21
    mov     w9, #12
    scvtf   d0, w9
    bl      _objc_msgSend

    GET_SEL L_sel_set_line_cap_style
    mov     x1, x0
    mov     x0, x21
    mov     x2, #1
    bl      _objc_msgSend

    GET_SEL L_sel_move_to_point
    mov     x22, x0
    GET_SEL L_sel_line_to_point
    mov     x23, x0

    mov     x0, x21
    mov     x1, x22
    add     w9, w24, #35
    scvtf   d0, w9
    add     w9, w28, #35
    scvtf   d1, w9
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    add     w9, w24, #125
    scvtf   d0, w9
    add     w9, w28, #125
    scvtf   d1, w9
    bl      _objc_msgSend

    mov     x0, x21
    mov     x1, x22
    add     w9, w24, #125
    scvtf   d0, w9
    add     w9, w28, #35
    scvtf   d1, w9
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    add     w9, w24, #35
    scvtf   d0, w9
    add     w9, w28, #125
    scvtf   d1, w9
    bl      _objc_msgSend

    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_system_blue_color
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x20, x0
    GET_SEL L_sel_set_stroke
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend

    GET_SEL L_sel_stroke
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend

L_draw_next_cell:
    add     w26, w26, #1
    b       L_draw_cell_loop

// Draw result feedback over the completed board.  Wins get a green line
// through the exact winning triple; draws get a large centered label.
L_draw_result_overlay:
    LOAD_ADDR x9, _game_over
    ldrb    w10, [x9]
    cmp     w10, #3
    b.eq    L_draw_draw_label
    cmp     w10, #1
    b.lt    L_draw_done
    cmp     w10, #2
    b.gt    L_draw_done

    // Select four endpoint coordinates from the winning-line table.
    LOAD_ADDR x9, _winning_line
    ldrb    w10, [x9]
    LOAD_ADDR x20, L_win_line_points
    add     x20, x20, w10, uxtw #3     // eight bytes per line
    ldrh    w24, [x20, #0]             // start x
    ldrh    w25, [x20, #2]             // start y
    ldrh    w26, [x20, #4]             // end x
    ldrh    w27, [x20, #6]             // end y

    LOAD_ADDR x0, L_class_nsbezierpath
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_bezier_path
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x21, x0

    GET_SEL L_sel_set_line_width
    mov     x1, x0
    mov     x0, x21
    mov     w9, #14
    scvtf   d0, w9
    bl      _objc_msgSend

    GET_SEL L_sel_set_line_cap_style
    mov     x1, x0
    mov     x0, x21
    mov     x2, #1                     // round line caps
    bl      _objc_msgSend

    GET_SEL L_sel_move_to_point
    mov     x22, x0
    GET_SEL L_sel_line_to_point
    mov     x23, x0

    mov     x0, x21
    mov     x1, x22
    scvtf   d0, w24
    scvtf   d1, w25
    bl      _objc_msgSend
    mov     x0, x21
    mov     x1, x23
    scvtf   d0, w26
    scvtf   d1, w27
    bl      _objc_msgSend

    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_system_green_color
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend
    mov     x20, x0
    GET_SEL L_sel_set_stroke
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend

    GET_SEL L_sel_stroke
    mov     x1, x0
    mov     x0, x21
    bl      _objc_msgSend
    b       L_draw_done

L_draw_draw_label:
    // Build the NSString "DRAW".
    LOAD_ADDR x0, L_class_nsstring
    bl      _objc_getClass
    mov     x20, x0
    GET_SEL L_sel_string_with_utf8
    mov     x1, x0
    mov     x0, x20
    LOAD_ADDR x2, L_draw_overlay_text
    bl      _objc_msgSend
    mov     x20, x0                    // string

    // Use a large bold system font.
    LOAD_ADDR x0, L_class_nsfont
    bl      _objc_getClass
    mov     x21, x0
    GET_SEL L_sel_bold_system_font_of_size
    mov     x1, x0
    mov     x0, x21
    mov     w9, #72
    scvtf   d0, w9
    bl      _objc_msgSend
    mov     x21, x0                    // font

    // labelColor automatically remains readable in light and dark mode.
    LOAD_ADDR x0, L_class_nscolor
    bl      _objc_getClass
    mov     x22, x0
    GET_SEL L_sel_label_color
    mov     x1, x0
    mov     x0, x22
    bl      _objc_msgSend
    mov     x22, x0                    // color

    // NSDictionary *attributes = @{
    //     NSFontAttributeName: font,
    //     NSForegroundColorAttributeName: color
    // };
    stp     x21, x22, [sp, #96]        // object array
    adrp    x9, _NSFontAttributeName@GOTPAGE
    ldr     x9, [x9, _NSFontAttributeName@GOTPAGEOFF]
    ldr     x9, [x9]
    adrp    x10, _NSForegroundColorAttributeName@GOTPAGE
    ldr     x10, [x10, _NSForegroundColorAttributeName@GOTPAGEOFF]
    ldr     x10, [x10]
    stp     x9, x10, [sp, #112]        // key array

    LOAD_ADDR x0, L_class_nsdictionary
    bl      _objc_getClass
    mov     x23, x0
    GET_SEL L_sel_dictionary_with_objects_keys_count
    mov     x1, x0
    mov     x0, x23
    add     x2, sp, #96
    add     x3, sp, #112
    mov     x4, #2
    bl      _objc_msgSend
    mov     x23, x0                    // attributes

    // Ask AppKit for the rendered size, then center the word in the window.
    GET_SEL L_sel_draw_at_point_with_attributes
    mov     x24, x0
    GET_SEL L_sel_size_with_attributes
    mov     x25, x0
    mov     x0, x20
    mov     x1, x25
    mov     x2, x23
    bl      _objc_msgSend              // NSSize in d0,d1

    LOAD_ADDR x9, L_double_600
    ldr     d2, [x9]
    fsub    d0, d2, d0
    fsub    d1, d2, d1
    fmov    d2, #0.5
    fmul    d0, d0, d2
    fmul    d1, d1, d2
    mov     x0, x20
    mov     x1, x24
    mov     x2, x23
    bl      _objc_msgSend

L_draw_done:
    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #160
    ret


// void -[AssemblyTicTacToeView mouseDown:(NSEvent *)event]
.p2align 2
_game_view_mouse_down:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0                    // self
    mov     x20, x2                    // event

    // Once a game is over, the next mouse click starts a fresh board.
    LOAD_ADDR x9, _game_over
    ldrb    w10, [x9]
    cbz     w10, L_mouse_active_game
    bl      _reset_game
    b       L_mouse_refresh

L_mouse_active_game:
    // NSPoint p = [self convertPoint:[event locationInWindow] fromView:nil];
    GET_SEL L_sel_convert_point_from_view
    mov     x21, x0
    GET_SEL L_sel_location_in_window
    mov     x1, x0
    mov     x0, x20
    bl      _objc_msgSend              // d0=x, d1=y
    mov     x0, x19
    mov     x1, x21
    mov     x2, #0
    bl      _objc_msgSend              // converted point in d0,d1

    // Ignore clicks outside the 480x480 board.
    fmov    d4, d0
    fmov    d5, d1
    LOAD_ADDR x9, L_double_60
    ldr     d2, [x9]
    fcmp    d4, d2
    b.lt    L_mouse_return
    fcmp    d5, d2
    b.lt    L_mouse_return
    LOAD_ADDR x9, L_double_540
    ldr     d3, [x9]
    fcmp    d4, d3
    b.ge    L_mouse_return
    fcmp    d5, d3
    b.ge    L_mouse_return

    // col = trunc((x - 60) / 160), row likewise.
    fsub    d4, d4, d2
    fsub    d5, d5, d2
    LOAD_ADDR x9, L_double_160
    ldr     d3, [x9]
    fdiv    d4, d4, d3
    fdiv    d5, d5, d3
    fcvtzs  w21, d4                    // col
    fcvtzs  w22, d5                    // row
    mov     w9, #3
    madd    w21, w22, w9, w21          // cell index

    LOAD_ADDR x22, _board
    ldrb    w9, [x22, w21, uxtw]
    cbnz    w9, L_mouse_return          // occupied cell: no move

    LOAD_ADDR x9, _current_player
    ldrb    w23, [x9]
    strb    w23, [x22, w21, uxtw]

    LOAD_ADDR x10, _move_count
    ldrb    w11, [x10]
    add     w11, w11, #1
    strb    w11, [x10]

    mov     w0, w23
    bl      _check_winner
    cbz     w0, L_mouse_check_draw

    sub     w10, w0, #1               // convert 1..8 to table index 0..7
    LOAD_ADDR x9, _winning_line
    strb    w10, [x9]
    LOAD_ADDR x9, _game_over
    strb    w23, [x9]                  // 1 = X won, 2 = O won
    b       L_mouse_refresh

L_mouse_check_draw:
    LOAD_ADDR x9, _move_count
    ldrb    w10, [x9]
    cmp     w10, #9
    b.ne    L_mouse_next_turn
    mov     w10, #3                    // 3 = draw
    LOAD_ADDR x9, _game_over
    strb    w10, [x9]
    b       L_mouse_refresh

L_mouse_next_turn:
    // Player values are 1 and 2: next = 3 - current.
    mov     w10, #3
    sub     w23, w10, w23
    LOAD_ADDR x9, _current_player
    strb    w23, [x9]

L_mouse_refresh:
    mov     x0, x19
    bl      _update_window_title

    GET_SEL L_sel_set_needs_display
    mov     x1, x0
    mov     x0, x19
    mov     x2, #1
    bl      _objc_msgSend

L_mouse_return:
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret


// Reset all game state.  No libc routine is used.
.p2align 2
_reset_game:
    LOAD_ADDR x9, _board
    stp     xzr, xzr, [x9]             // clears the 9 board bytes (plus padding)
    LOAD_ADDR x9, _current_player
    mov     w10, #1
    strb    w10, [x9]
    LOAD_ADDR x9, _game_over
    strb    wzr, [x9]
    LOAD_ADDR x9, _move_count
    strb    wzr, [x9]
    LOAD_ADDR x9, _winning_line
    strb    wzr, [x9]
    ret


// int check_winner(int player)
// Returns the winning line number (1..8), or zero when there is no winner.
.p2align 2
_check_winner:
    LOAD_ADDR x9, L_win_lines
    LOAD_ADDR x10, _board
    mov     w11, #8

L_check_line:
    ldrb    w12, [x9], #1
    ldrb    w13, [x9], #1
    ldrb    w14, [x9], #1
    ldrb    w15, [x10, w12, uxtw]
    cmp     w15, w0
    b.ne    L_check_next
    ldrb    w15, [x10, w13, uxtw]
    cmp     w15, w0
    b.ne    L_check_next
    ldrb    w15, [x10, w14, uxtw]
    cmp     w15, w0
    b.eq    L_check_yes

L_check_next:
    subs    w11, w11, #1
    b.ne    L_check_line
    mov     w0, #0
    ret

L_check_yes:
    mov     w0, #9
    sub     w0, w0, w11                // first line -> 1, last line -> 8
    ret


// void update_window_title(NSView *view)
// The title bar doubles as the status display and restart instruction.
.p2align 2
_update_window_title:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0

    GET_SEL L_sel_window
    mov     x1, x0
    mov     x0, x19
    bl      _objc_msgSend
    mov     x20, x0
    cbz     x20, L_title_done

    LOAD_ADDR x9, _game_over
    ldrb    w10, [x9]
    cbz     w10, L_title_active
    cmp     w10, #1
    b.eq    L_title_x_wins
    cmp     w10, #2
    b.eq    L_title_o_wins
    LOAD_ADDR x21, L_title_draw
    b       L_title_make_string

L_title_x_wins:
    LOAD_ADDR x21, L_title_x_won
    b       L_title_make_string

L_title_o_wins:
    LOAD_ADDR x21, L_title_o_won
    b       L_title_make_string

L_title_active:
    LOAD_ADDR x9, _current_player
    ldrb    w10, [x9]
    cmp     w10, #1
    b.eq    L_title_x_turn
    LOAD_ADDR x21, L_title_o_turn
    b       L_title_make_string

L_title_x_turn:
    LOAD_ADDR x21, L_title_x_turn_text

L_title_make_string:
    LOAD_ADDR x0, L_class_nsstring
    bl      _objc_getClass
    mov     x22, x0
    GET_SEL L_sel_string_with_utf8
    mov     x1, x0
    mov     x0, x22
    mov     x2, x21
    bl      _objc_msgSend
    mov     x21, x0

    GET_SEL L_sel_set_title
    mov     x1, x0
    mov     x0, x20
    mov     x2, x21
    bl      _objc_msgSend

L_title_done:
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret


.section __TEXT,__cstring,cstring_literals

// Objective-C class names
L_class_autorelease_pool: .asciz "NSAutoreleasePool"
L_class_application:      .asciz "NSApplication"
L_class_nsobject:         .asciz "NSObject"
L_class_nsview:           .asciz "NSView"
L_class_nswindow:         .asciz "NSWindow"
L_class_nscolor:          .asciz "NSColor"
L_class_nsbezierpath:     .asciz "NSBezierPath"
L_class_nsstring:         .asciz "NSString"
L_class_nsfont:           .asciz "NSFont"
L_class_nsdictionary:     .asciz "NSDictionary"
L_delegate_class_name:    .asciz "AssemblyAppDelegate"
L_view_class_name:        .asciz "AssemblyTicTacToeView"

// Objective-C selector names
L_sel_alloc:                              .asciz "alloc"
L_sel_init:                               .asciz "init"
L_sel_new:                                .asciz "new"
L_sel_drain:                              .asciz "drain"
L_sel_shared_application:                 .asciz "sharedApplication"
L_sel_set_activation_policy:              .asciz "setActivationPolicy:"
L_sel_set_delegate:                       .asciz "setDelegate:"
L_sel_should_terminate_after_last_window: .asciz "applicationShouldTerminateAfterLastWindowClosed:"
L_sel_is_flipped:                         .asciz "isFlipped"
L_sel_accepts_first_responder:            .asciz "acceptsFirstResponder"
L_sel_draw_rect:                          .asciz "drawRect:"
L_sel_mouse_down:                         .asciz "mouseDown:"
L_sel_window_init:                        .asciz "initWithContentRect:styleMask:backing:defer:"
L_sel_set_released_when_closed:           .asciz "setReleasedWhenClosed:"
L_sel_init_with_frame:                    .asciz "initWithFrame:"
L_sel_set_content_view:                   .asciz "setContentView:"
L_sel_set_initial_first_responder:        .asciz "setInitialFirstResponder:"
L_sel_center:                             .asciz "center"
L_sel_make_key_and_order_front:           .asciz "makeKeyAndOrderFront:"
L_sel_activate_ignoring_other_apps:       .asciz "activateIgnoringOtherApps:"
L_sel_run:                                .asciz "run"
L_sel_window_background_color:            .asciz "windowBackgroundColor"
L_sel_separator_color:                    .asciz "separatorColor"
L_sel_system_blue_color:                  .asciz "systemBlueColor"
L_sel_system_orange_color:                .asciz "systemOrangeColor"
L_sel_system_green_color:                 .asciz "systemGreenColor"
L_sel_label_color:                        .asciz "labelColor"
L_sel_set_fill:                           .asciz "setFill"
L_sel_set_stroke:                         .asciz "setStroke"
L_sel_bounds:                             .asciz "bounds"
L_sel_bezier_path:                        .asciz "bezierPath"
L_sel_bezier_path_with_oval:              .asciz "bezierPathWithOvalInRect:"
L_sel_set_line_width:                     .asciz "setLineWidth:"
L_sel_set_line_cap_style:                 .asciz "setLineCapStyle:"
L_sel_move_to_point:                      .asciz "moveToPoint:"
L_sel_line_to_point:                      .asciz "lineToPoint:"
L_sel_stroke:                             .asciz "stroke"
L_sel_convert_point_from_view:            .asciz "convertPoint:fromView:"
L_sel_location_in_window:                 .asciz "locationInWindow"
L_sel_set_needs_display:                  .asciz "setNeedsDisplay:"
L_sel_window:                             .asciz "window"
L_sel_string_with_utf8:                   .asciz "stringWithUTF8String:"
L_sel_set_title:                          .asciz "setTitle:"
L_sel_bold_system_font_of_size:           .asciz "boldSystemFontOfSize:"
L_sel_dictionary_with_objects_keys_count: .asciz "dictionaryWithObjects:forKeys:count:"
L_sel_size_with_attributes:               .asciz "sizeWithAttributes:"
L_sel_draw_at_point_with_attributes:      .asciz "drawAtPoint:withAttributes:"

// Objective-C method type encodings used during dynamic class registration.
L_type_bool:        .asciz "B@:"
L_type_bool_object: .asciz "B@:@"
L_type_void_object: .asciz "v@:@"
L_type_draw_rect:   .asciz "v@:{CGRect={CGPoint=dd}{CGSize=dd}}"

// User-visible title/status strings
L_title_x_turn_text: .asciz "Assembly Tic-Tac-Toe - X's turn"
L_title_o_turn:      .asciz "Assembly Tic-Tac-Toe - O's turn"
L_title_x_won:       .asciz "X wins! Click anywhere to play again"
L_title_o_won:       .asciz "O wins! Click anywhere to play again"
L_title_draw:        .asciz "Draw! Click anywhere to play again"
L_draw_overlay_text: .asciz "DRAW"


.section __TEXT,__const
.p2align 3
L_double_6:   .double 6.0
L_double_60:  .double 60.0
L_double_160: .double 160.0
L_double_220: .double 220.0
L_double_380: .double 380.0
L_double_540: .double 540.0
L_double_600: .double 600.0

// Rows, columns, and diagonals, expressed as board byte indexes.
L_win_lines:
    .byte 0, 1, 2
    .byte 3, 4, 5
    .byte 6, 7, 8
    .byte 0, 3, 6
    .byte 1, 4, 7
    .byte 2, 5, 8
    .byte 0, 4, 8
    .byte 2, 4, 6

// Green strike-through endpoints for the same eight winning lines.
// Each entry is startX, startY, endX, endY as unsigned 16-bit coordinates.
.p2align 1
L_win_line_points:
    .short 90, 140, 510, 140           // top row
    .short 90, 300, 510, 300           // middle row
    .short 90, 460, 510, 460           // bottom row
    .short 140, 90, 140, 510           // left column
    .short 300, 90, 300, 510           // middle column
    .short 460, 90, 460, 510           // right column
    .short 100, 100, 500, 500           // top-left to bottom-right
    .short 500, 100, 100, 500           // top-right to bottom-left


.section __DATA,__data
.p2align 4
_board:
    .space 16, 0                       // nine cells plus safe clear padding
_current_player:
    .byte 1                            // 1 = X, 2 = O
_game_over:
    .byte 0                            // 0 active, 1 X, 2 O, 3 draw
_move_count:
    .byte 0
_winning_line:
    .byte 0                            // index into L_win_line_points

.subsections_via_symbols
