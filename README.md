# cursive-text for D

Convert plain text to Unicode cursive letters and back. Only Phobos is needed.

```d
import cursive_text;

assert(convert("Hello") == "ℋℯ𝓁𝓁ℴ");
assert(convert("Hello", Style.boldScript) == "𝓗𝓮𝓵𝓵𝓸");
assert(toPlain("𝓗𝓮𝓵𝓵𝓸") == "Hello");
```

Add it with `dub add cursive-text`.

There are nine styles; only `script` and `boldScript` are real cursive. Converting one `dchar` at a
time is `@nogc nothrow`. Accents, punctuation and emoji pass through unchanged.

Screen readers may skip these letters, so don't use them for text that people must be able to read.

I also built [Get Cursive Generator](https://getcursivegenerator.com/), a web version with the same
letter tables.

MIT license.
