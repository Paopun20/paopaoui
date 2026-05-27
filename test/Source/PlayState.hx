package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import paopao.ui.elements.MenuBar;
import paopao.ui.elements.PaoTheme;

class PlayState extends FlxState {
	var status:FlxText;

	override public function create():Void {
		super.create();

		FlxG.camera.bgColor = 0xff0c0f14;

		status = new FlxText(16, 56, 600, "Click the menu items to test callbacks and dropdowns.", 14);
		status.color = 0xffd8dee9;
		add(status);

		var theme = new PaoTheme(
			0xff111318,
			0xff1b1f27,
			0xff333946,
			0xfff2f5f8,
			0xff2a303a,
			0xff3a4252,
			30,
			12,
			26
		);

		var menu = new MenuBar([
			{
				label: "File",
				children: [
					{label: "New", onClick: function() setStatus("File > New clicked")},
					{label: "Open", onClick: function() setStatus("File > Open clicked")},
					{label: "Save", onClick: function() setStatus("File > Save clicked")}
				]
			},
			{
				label: "Edit",
				children: [
					{label: "Undo", onClick: function() setStatus("Edit > Undo clicked")},
					{label: "Redo", onClick: function() setStatus("Edit > Redo clicked")}
				]
			},
			{label: "Run", onClick: function() setStatus("Run clicked")},
			{
				label: "Help",
				children: [
					{label: "About", onClick: function() setStatus("Help > About clicked")}
				]
			}
		], 0, 0, FlxG.width, theme);

		add(menu);
	}

	function setStatus(message:String):Void {
		status.text = message;
	}
}
