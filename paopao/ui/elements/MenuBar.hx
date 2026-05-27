package paopao.ui.elements;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;

typedef MenuBarItem = {
    var label:String;
    @:optional var onClick:Void->Void;
    @:optional var children:Array<MenuBarItem>;
}

class MenuBar extends BaseElement {
    var items:Array<MenuBarItem>;
    var topButtons:Array<FlxSprite>;
    var topLabels:Array<FlxText>;
    var dropdownGroup:FlxSpriteGroup;
    var dropdownButtons:Array<FlxSprite>;
    var dropdownLabels:Array<FlxText>;
    var activeIndex:Int = -1;

    public function new(?items:Array<MenuBarItem>, x:Float = 0, y:Float = 0, width:Int = 0, ?theme:PaoTheme) {
        this.items = items != null ? items : [];
        topButtons = [];
        topLabels = [];
        dropdownButtons = [];
        dropdownLabels = [];

        var barWidth = width > 0 ? width : FlxG.width;
        super(x, y, barWidth, (theme != null ? theme : PaoTheme.dark()).menuBarHeight, theme);

        dropdownGroup = new FlxSpriteGroup();
        add(dropdownGroup);
        buildItems();
        redraw();
    }

    override public function redraw():Void {
        drawBackground(theme.background);

        for (button in topButtons) {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), theme.background, true);
        }

        for (label in topLabels) {
            label.color = theme.text;
        }

        if (activeIndex >= 0) {
            openDropdown(activeIndex);
        }
    }

    public function setItems(items:Array<MenuBarItem>):Void {
        this.items = items != null ? items : [];
        closeDropdown();
        buildItems();
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        #if FLX_MOUSE
        updateTopHover();
        updateDropdownHover();

        if (FlxG.mouse.justPressed) {
            handleMouseClick();
        }
        #end
    }

    function buildItems():Void {
        clearTopItems();

        var nextX = 0;
        for (i in 0...items.length) {
            var item = items[i];
            var buttonWidth = getItemWidth(item.label);
            var button = new FlxSprite(nextX, 0);
            button.makeGraphic(buttonWidth, theme.menuBarHeight, theme.background, true);
            add(button);

            var label = new FlxText(nextX + theme.itemPadding, 5, buttonWidth - theme.itemPadding * 2, item.label, 12);
            label.color = theme.text;
            label.alignment = CENTER;
            add(label);

            topButtons.push(button);
            topLabels.push(label);
            nextX += buttonWidth;
        }
    }

    function clearTopItems():Void {
        for (button in topButtons) {
            remove(button, true);
            button.destroy();
        }

        for (label in topLabels) {
            remove(label, true);
            label.destroy();
        }

        topButtons = [];
        topLabels = [];
    }

    function handleMouseClick():Void {
        for (i in 0...topButtons.length) {
            if (mouseOver(topButtons[i])) {
                activateTopItem(i);
                return;
            }
        }

        if (activeIndex >= 0) {
            for (i in 0...dropdownButtons.length) {
                if (mouseOver(dropdownButtons[i])) {
                    activateDropdownItem(i);
                    return;
                }
            }

            closeDropdown();
        }
    }

    function activateTopItem(index:Int):Void {
        var item = items[index];
        if (item.onClick != null) {
            item.onClick();
        }

        if (hasChildren(item)) {
            if (activeIndex == index) {
                closeDropdown();
            } else {
                openDropdown(index);
            }
        } else {
            closeDropdown();
        }
    }

    function activateDropdownItem(index:Int):Void {
        if (activeIndex < 0 || activeIndex >= items.length) {
            closeDropdown();
            return;
        }

        var child = items[activeIndex].children[index];
        if (child.onClick != null) {
            child.onClick();
        }

        closeDropdown();
    }

    function openDropdown(index:Int):Void {
        clearDropdown();
        activeIndex = index;

        var item = items[index];
        if (!hasChildren(item)) {
            closeDropdown();
            return;
        }

        var children = item.children;
        var dropdownWidth = getDropdownWidth(children);
        var dropdownX = topButtons[index].x;

        for (i in 0...children.length) {
            var rowY = theme.menuBarHeight + i * theme.dropdownRowHeight;
            var row = new FlxSprite(dropdownX, rowY);
            row.makeGraphic(dropdownWidth, theme.dropdownRowHeight, theme.surface, true);
            dropdownGroup.add(row);

            var label = new FlxText(dropdownX + theme.itemPadding, rowY + 4, dropdownWidth - theme.itemPadding * 2, children[i].label, 12);
            label.color = theme.text;
            dropdownGroup.add(label);

            dropdownButtons.push(row);
            dropdownLabels.push(label);
        }

        topButtons[index].makeGraphic(Std.int(topButtons[index].width), Std.int(topButtons[index].height), theme.active, true);
    }

    function closeDropdown():Void {
        activeIndex = -1;
        clearDropdown();
        resetTopButtons();
    }

    function clearDropdown():Void {
        for (button in dropdownButtons) {
            dropdownGroup.remove(button, true);
            button.destroy();
        }

        for (label in dropdownLabels) {
            dropdownGroup.remove(label, true);
            label.destroy();
        }

        dropdownButtons = [];
        dropdownLabels = [];
    }

    function updateTopHover():Void {
        for (i in 0...topButtons.length) {
            var color = theme.background;
            if (activeIndex == i) {
                color = theme.active;
            } else if (mouseOver(topButtons[i])) {
                color = theme.hover;
            }

            topButtons[i].makeGraphic(Std.int(topButtons[i].width), Std.int(topButtons[i].height), color, true);
        }
    }

    function updateDropdownHover():Void {
        for (i in 0...dropdownButtons.length) {
            var color = mouseOver(dropdownButtons[i]) ? theme.hover : theme.surface;
            dropdownButtons[i].makeGraphic(Std.int(dropdownButtons[i].width), Std.int(dropdownButtons[i].height), color, true);
        }
    }

    function resetTopButtons():Void {
        for (button in topButtons) {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), theme.background, true);
        }
    }

    function hasChildren(item:MenuBarItem):Bool {
        return item.children != null && item.children.length > 0;
    }

    function getItemWidth(label:String):Int {
        return Std.int(Math.max(48, label.length * 14 + theme.itemPadding * 2));
    }

    function getDropdownWidth(children:Array<MenuBarItem>):Int {
        var width = 80;
        for (child in children) {
            width = Std.int(Math.max(width, getItemWidth(child.label)));
        }
        return width;
    }

    function mouseOver(sprite:FlxSprite):Bool {
        #if FLX_MOUSE
        return FlxG.mouse.overlaps(sprite);
        #else
        return false;
        #end
    }
}
