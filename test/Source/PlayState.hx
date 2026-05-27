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

		var menu = new MenuBar(0, 0, FlxG.width, theme);

		var file = menu.addDropdown("File");
		file.addItem("New").onClick.add(function() setStatus("File > New clicked"));
		file.addItem("Open").onClick.add(function() setStatus("File > Open clicked"));
		file.addItem("Save").onClick.add(function() setStatus("File > Save clicked"));

		var edit = menu.addDropdown("Edit");
		edit.addItem("Undo").onClick.add(function() setStatus("Edit > Undo clicked"));
		edit.addItem("Redo").onClick.add(function() setStatus("Edit > Redo clicked"));

		var run = menu.addItem("Run");
		run.onClick.add(function() setStatus("Run clicked"));

		var help = menu.addDropdown("Help");
		help.addItem("About").onClick.add(function() setStatus("Help > About clicked"));

		add(menu);
	}

	function setStatus(message:String):Void {
		status.text = message;
	}
}
