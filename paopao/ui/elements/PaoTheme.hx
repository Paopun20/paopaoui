package paopao.ui.elements;

import flixel.util.FlxColor;

class PaoTheme {
    public var background:Int;
    public var surface:Int;
    public var border:Int;
    public var text:Int;
    public var hover:Int;
    public var active:Int;
    public var menuBarHeight:Int;
    public var itemPadding:Int;
    public var dropdownRowHeight:Int;

    public function new(
        background:Int = 0xff101216,
        surface:Int = 0xff181b21,
        border:Int = 0xff2b3038,
        text:Int = FlxColor.WHITE,
        hover:Int = 0xff252a33,
        active:Int = 0xff313846,
        menuBarHeight:Int = 28,
        itemPadding:Int = 10,
        dropdownRowHeight:Int = 24
    ) {
        this.background = background;
        this.surface = surface;
        this.border = border;
        this.text = text;
        this.hover = hover;
        this.active = active;
        this.menuBarHeight = menuBarHeight;
        this.itemPadding = itemPadding;
        this.dropdownRowHeight = dropdownRowHeight;
    }

    public static function dark():PaoTheme {
        return new PaoTheme();
    }
}
