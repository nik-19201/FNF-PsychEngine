package debug;

import flixel.FlxG;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.system.System;

class FPSCounter extends TextField
{
	public var currentFPS(default, null):Int;

	public var memoryMegas(get, never):Float;

	@:noCompletion private var times:Array<Float>;
	@:noCompletion private var _headIndex:Int = 0;
	@:noCompletion private var _lastFPS:Int = -1;
	@:noCompletion private var _lastMem:Float = -1;

	public function new(x:Float = 10, y:Float = 10, color:Int = 0x000000)
	{
		super();

		this.x = x;
		this.y = y;

		currentFPS = 0;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("_sans", 14, color);
		autoSize = LEFT;
		multiline = true;
		text = "FPS: ";

		times = [];
	}

	var deltaTimeout:Float = 250.0;

	private override function __enterFrame(deltaTime:Float):Void
	{
		if (!visible) return;

		final now:Float = haxe.Timer.stamp() * 1000;
		times.push(now);
		final cutoff:Float = now - 1000;
		while (_headIndex < times.length && times[_headIndex] < cutoff) {
			_headIndex++;
		}
		if (_headIndex > 64) {
			times.splice(0, _headIndex);
			_headIndex = 0;
		}

		deltaTimeout += deltaTime;
		if (deltaTimeout < 250) return;
		deltaTimeout = 0.0;

		final count:Int = times.length - _headIndex;
		currentFPS = count < FlxG.updateFramerate ? count : FlxG.updateFramerate;
		updateText();
	}

	public dynamic function updateText():Void {
		final mem:Float = memoryMegas;
		if (currentFPS == _lastFPS && mem == _lastMem) return;
		_lastFPS = currentFPS;
		_lastMem = mem;

		text = 'FPS: ${currentFPS}'
		+ '\nMemory: ${flixel.util.FlxStringUtil.formatBytes(mem)}';

		textColor = currentFPS < FlxG.drawFramerate * 0.5 ? 0xFFFF0000 : 0xFFFFFFFF;
	}

	inline function get_memoryMegas():Float
		return cpp.vm.Gc.memInfo64(cpp.vm.Gc.MEM_INFO_USAGE);
}
