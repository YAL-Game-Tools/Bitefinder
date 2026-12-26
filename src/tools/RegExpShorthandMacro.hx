package tools;

import haxe.macro.Expr;

class RegExpShorthandMacro {
	public static macro function jr(ereg:ExprOf<EReg>) {
		switch (ereg.expr) {
			case EConst(CRegexp(r, opt)):
				//return macro new js.lib.RegExp($v{r}, $v{opt});
				var snip = '/$r/$opt';
				return macro (js.Syntax.code($v{snip}):js.lib.RegExp);
			default:
				throw "Expected a ~/regexp/";
		}
	}
}