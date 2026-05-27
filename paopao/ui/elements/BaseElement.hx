package paopao.ui.elements;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;

class BaseElement extends FlxSpriteGroup {
    public var theme(default, null):PaoTheme;
    public var elementWidth(default, null):Int;
    public var elementHeight(default, null):Int;

    var background:FlxSprite;

    public function new(x:Float = 0, y:Float = 0, width:Int = 0, height:Int = 0, ?theme:PaoTheme) {
        super(x, y);

        this.theme = theme != null ? theme : PaoTheme.dark();
        elementWidth = width;
        elementHeight = height;

        background = new FlxSprite();
        add(background);
        drawBackground(this.theme.surface);
    }

    public function setTheme(theme:PaoTheme):Void {
        this.theme = theme != null ? theme : PaoTheme.dark();
        redraw();
    }

    public function resize(width:Int, height:Int):Void {
        elementWidth = width;
        elementHeight = height;
        redraw();
    }

    public function redraw():Void {
        drawBackground(theme.surface);
    }

    function drawBackground(color:Int):Void {
        if (elementWidth <= 0 || elementHeight <= 0) {
            background.visible = false;
            return;
        }

        background.visible = true;
        background.makeGraphic(elementWidth, elementHeight, color, true);
    }
}
