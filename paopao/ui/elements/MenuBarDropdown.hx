package paopao.ui.elements;

class MenuBarDropdown extends MenuBarItem {
    public var children(default, null):Array<MenuBarItem>;

    public function new(owner:MenuBar, labels:String = "", ?parent:MenuBarDropdown) {
        super(owner, labels, parent);
        children = [];
    }

    public function addItem(labels:String = ""):MenuBarItem {
        var item = new MenuBarItem(owner, labels, this);
        children.push(item);
        owner.childAdded(this, item);
        return item;
    }

    public function addDropdown(labels:String = ""):MenuBarDropdown {
        var dropdown = new MenuBarDropdown(owner, labels, this);
        children.push(dropdown);
        owner.childAdded(this, dropdown);
        return dropdown;
    }
}
