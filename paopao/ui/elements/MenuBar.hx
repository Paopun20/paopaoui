package paopao.ui.elements;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;

class MenuBar extends BaseElement {
    var entries:Array<MenuBarItem>;
    var topButtons:Array<FlxSprite>;
    var topLabels:Array<FlxText>;
    var dropdownGroup:FlxSpriteGroup;
    var dropdownButtons:Array<FlxSprite>;
    var dropdownLabels:Array<FlxText>;
    var dropdownItems:Array<MenuBarItem>;
    var openPath:Array<MenuBarDropdown>;

    public function new(x:Float = 0, y:Float = 0, width:Int = 0, ?theme:PaoTheme) {
        entries = [];
        topButtons = [];
        topLabels = [];
        dropdownButtons = [];
        dropdownLabels = [];
        dropdownItems = [];
        openPath = [];

        var barWidth = width > 0 ? width : FlxG.width;
        super(x, y, barWidth, (theme != null ? theme : PaoTheme.dark()).menuBarHeight, theme);

        dropdownGroup = new FlxSpriteGroup();
        add(dropdownGroup);
        redraw();
    }

    public function addItem(labels:String = ""):MenuBarItem {
        var item = new MenuBarItem(this, labels);
        entries.push(item);
        rebuild();
        return item;
    }

    public function addDropdown(labels:String = ""):MenuBarDropdown {
        var dropdown = new MenuBarDropdown(this, labels);
        entries.push(dropdown);
        rebuild();
        return dropdown;
    }

    override public function redraw():Void {
        drawBackground(theme.background);
        drawTopButtons();
        drawDropdownButtons();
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

    function rebuild():Void {
        closeDropdowns();
        clearTopItems();
        buildTopItems();
        redraw();
    }

    function buildTopItems():Void {
        var nextX = 0;

        for (entry in entries) {
            var buttonWidth = getItemWidth(entry.labels);
            var button = new FlxSprite(nextX, 0);
            button.makeGraphic(buttonWidth, theme.menuBarHeight, theme.background, true);
            add(button);

            var label = new FlxText(nextX + theme.itemPadding, 5, buttonWidth - theme.itemPadding * 2, entry.labels, 12);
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
                activateTopEntry(i);
                return;
            }
        }

        for (i in 0...dropdownButtons.length) {
            if (mouseOver(dropdownButtons[i])) {
                activateDropdownEntry(dropdownItems[i]);
                return;
            }
        }

        closeDropdowns();
    }

    function activateTopEntry(index:Int):Void {
        var entry = entries[index];
        entry.onClick.dispatch();

        if (Std.isOfType(entry, MenuBarDropdown)) {
            var dropdown:MenuBarDropdown = cast entry;
            if (isOpen(dropdown)) {
                closeDropdowns();
            } else {
                openPath = [dropdown];
                renderDropdowns();
            }
            return;
        }

        closeDropdowns();
    }

    function activateDropdownEntry(entry:MenuBarItem):Void {
        entry.onClick.dispatch();

        if (Std.isOfType(entry, MenuBarDropdown)) {
            var dropdown:MenuBarDropdown = cast entry;
            setOpenPath(dropdown);
            renderDropdowns();
            return;
        }

        closeDropdowns();
    }

    function setOpenPath(dropdown:MenuBarDropdown):Void {
        var path:Array<MenuBarDropdown> = [];
        var current:MenuBarDropdown = dropdown;

        while (current != null) {
            path.unshift(current);
            current = current.parent;
        }

        openPath = path;
    }

    function renderDropdowns():Void {
        clearDropdownItems();

        var xOffset:Float = 0;
        var yOffset:Float = theme.menuBarHeight;

        for (depth in 0...openPath.length) {
            var dropdown = openPath[depth];
            var children = dropdown.children;
            var panelWidth = getDropdownWidth(children);
            var panelX = depth == 0 ? topButtons[entries.indexOf(dropdown)].x : xOffset;
            var panelY = depth == 0 ? theme.menuBarHeight : yOffset;

            for (i in 0...children.length) {
                var rowY = panelY + i * theme.dropdownRowHeight;
                var row = new FlxSprite(panelX, rowY);
                row.makeGraphic(panelWidth, theme.dropdownRowHeight, theme.surface, true);
                dropdownGroup.add(row);

                var label = new FlxText(panelX + theme.itemPadding, rowY + 4, panelWidth - theme.itemPadding * 2, children[i].labels, 12);
                label.color = theme.text;
                dropdownGroup.add(label);

                dropdownButtons.push(row);
                dropdownLabels.push(label);
                dropdownItems.push(children[i]);
            }

            if (depth < openPath.length - 1) {
                var next = openPath[depth + 1];
                var childIndex = children.indexOf(next);
                xOffset = panelX + panelWidth;
                yOffset = panelY + childIndex * theme.dropdownRowHeight;
            }
        }

        drawTopButtons();
    }

    function closeDropdowns():Void {
        openPath = [];
        clearDropdownItems();
        drawTopButtons();
    }

    function clearDropdownItems():Void {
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
        dropdownItems = [];
    }

    function drawTopButtons():Void {
        for (i in 0...topButtons.length) {
            var color = isOpenEntry(entries[i]) ? theme.active : theme.background;
            topButtons[i].makeGraphic(Std.int(topButtons[i].width), Std.int(topButtons[i].height), color, true);
            topLabels[i].text = entries[i].labels;
            topLabels[i].color = theme.text;
        }
    }

    function drawDropdownButtons():Void {
        for (i in 0...dropdownButtons.length) {
            var color = isOpenEntry(dropdownItems[i]) ? theme.active : theme.surface;
            dropdownButtons[i].makeGraphic(Std.int(dropdownButtons[i].width), Std.int(dropdownButtons[i].height), color, true);
            dropdownLabels[i].text = dropdownItems[i].labels;
            dropdownLabels[i].color = theme.text;
        }
    }

    function updateTopHover():Void {
        for (i in 0...topButtons.length) {
            var color = theme.background;
            if (isOpenEntry(entries[i])) {
                color = theme.active;
            } else if (mouseOver(topButtons[i])) {
                color = theme.hover;
            }

            topButtons[i].makeGraphic(Std.int(topButtons[i].width), Std.int(topButtons[i].height), color, true);
        }
    }

    function updateDropdownHover():Void {
        for (i in 0...dropdownButtons.length) {
            var color = theme.surface;
            if (isOpenEntry(dropdownItems[i])) {
                color = theme.active;
            } else if (mouseOver(dropdownButtons[i])) {
                color = theme.hover;
            }

            dropdownButtons[i].makeGraphic(Std.int(dropdownButtons[i].width), Std.int(dropdownButtons[i].height), color, true);
        }
    }

    public function itemChanged(item:MenuBarItem):Void {
        if (entries.indexOf(item) >= 0) {
            rebuild();
            return;
        }

        renderDropdowns();
    }

    public function childAdded(parent:MenuBarDropdown, child:MenuBarItem):Void {
        if (isOpen(parent)) {
            renderDropdowns();
        }
    }

    function isOpen(dropdown:MenuBarDropdown):Bool {
        return openPath.indexOf(dropdown) >= 0;
    }

    function isOpenEntry(item:MenuBarItem):Bool {
        return Std.isOfType(item, MenuBarDropdown) && isOpen(cast item);
    }

    function getItemWidth(labels:String):Int {
        return Std.int(Math.max(48, labels.length * 14 + theme.itemPadding * 2));
    }

    function getDropdownWidth(children:Array<MenuBarItem>):Int {
        var width = 80;
        for (child in children) {
            width = Std.int(Math.max(width, getItemWidth(child.labels)));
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
