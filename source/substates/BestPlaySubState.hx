package substates;

import states.PlayState;

class BestPlaySubState extends MusicBeatSubstate
{
	var key:String;
	var title:String;

	public function new(key:String, title:String)
	{
		this.key = key;
		this.title = title;
		super();
	}

	static function all():Map<String, Dynamic>
	{
		if (FlxG.save.data.bestPlays == null)
			FlxG.save.data.bestPlays = new Map<String, Dynamic>();
		return FlxG.save.data.bestPlays;
	}

	// Chamado pelo Highscore quando a música termina
	public static function record(key:String)
	{
		var game = PlayState.instance;
		if (game == null || game.cpuControlled || game.practiceMode) return;

		var old:Dynamic = all().get(key);
		if (old != null && old.score >= game.songScore) return;

		all().set(key, {
			score: game.songScore,
			rating: Math.isNaN(game.ratingPercent) ? 0 : game.ratingPercent,
			fc: game.ratingFC,
			misses: game.songMisses,
			sick: game.ratingsData[0].hits,
			good: game.ratingsData[1].hits,
			bad: game.ratingsData[2].hits,
			shit: game.ratingsData[3].hits
		});
		FlxG.save.flush();
	}

	public static function deleteRecord(key:String)
	{
		all().remove(key);
		FlxG.save.flush();
	}

	override function create()
	{
		super.create();

		var bg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.alpha = 0.85;
		bg.scrollFactor.set();
		add(bg);

		var d:Dynamic = all().get(key);
		var text = title.toUpperCase() + '\n\n';
		if (d == null)
			text += 'Nenhuma jogada registrada ainda.';
		else
			text += 'Pontos: ${d.score}\n'
				+ 'Precisão: ${CoolUtil.floorDecimal(d.rating * 100, 2)}%\n'
				+ 'Classificação: ${d.fc}\n\n'
				+ 'Sick: ${d.sick}\nGood: ${d.good}\nBad: ${d.bad}\nShit: ${d.shit}\n'
				+ 'Erros: ${d.misses}';
		text += controls.mobileC ? '\n\nB para fechar' : '\n\nVOLTAR para fechar';

		var label = new FlxText(0, 0, FlxG.width, text, 32);
		label.setFormat(Paths.font('vcr.ttf'), 32, FlxColor.WHITE, CENTER);
		label.scrollFactor.set();
		label.screenCenter(Y);
		add(label);

		addTouchPad('NONE', 'B');
		addTouchPadCamera();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		if (controls.BACK)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			close();
		}
	}
}
