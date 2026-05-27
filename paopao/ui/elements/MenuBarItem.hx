package paopao.ui.elements;

import flixel.util.FlxSignal.FlxTypedSignal;

class MenuBarItem {
    public var onClick(default, null):FlxTypedSignal<Void->Void>;
    public var labels(get, set):String;
    public var label(get, set):String;
    public var owner(default, null):MenuBar;
    public var parent(default, null):MenuBarDropdown;

    var text:String;

    public function new(owner:MenuBar, labels:String = "", ?parent:MenuBarDropdown) {
        this.owner = owner;
        this.parent = parent;
        text = labels;
        onClick = new FlxTypedSignal<Void->Void>();
    }

    function get_labels():String {
        return text;
    }

    function set_labels(value:String):String {
        text = value;
        owner.itemChanged(this);
        return text;
    }

    function get_label():String {
        return labels;
    }

    function set_label(value:String):String {
        labels = value;
        return labels;
    }
}
