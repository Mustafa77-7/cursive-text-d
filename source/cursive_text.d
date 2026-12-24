/// Converts plain text to Unicode cursive and other letter styles, and back.
module cursive_text;

import std.array : appender;
import std.traits : EnumMembers;

@safe pure:

/// A letter style. Only `script` and `boldScript` are real cursive.
enum Style
{
    script, ///
    boldScript, ///
    italic, ///
    boldItalic, ///
    sansItalic, ///
    sansBoldItalic, ///
    fraktur, ///
    boldFraktur, ///
    doubleStruck, ///
}

private struct Table
{
    dchar upper, lower;
    uint digit; // 0 when the style has no digits
    dstring plain, styled; // letters encoded earlier, in the Letterlike Symbols block
}

private static immutable Table[Style.max + 1] tables = [
    Style.script: Table(0x1D49C, 0x1D4B6, 0, "BEFHILMRego", "ℬℰℱℋℐℒℳℛℯℊℴ"),
    Style.boldScript: Table(0x1D4D0, 0x1D4EA, 0x1D7CE),
    Style.italic: Table(0x1D434, 0x1D44E, 0, "h", "ℎ"),
    Style.boldItalic: Table(0x1D468, 0x1D482, 0x1D7CE),
    Style.sansItalic: Table(0x1D608, 0x1D622),
    Style.sansBoldItalic: Table(0x1D63C, 0x1D656, 0x1D7EC),
    Style.fraktur: Table(0x1D504, 0x1D51E, 0, "CHIRZ", "ℭℌℑℜℨ"),
    Style.boldFraktur: Table(0x1D56C, 0x1D586, 0x1D7CE),
    Style.doubleStruck: Table(0x1D538, 0x1D552, 0x1D7D8, "CHNPQRZ", "ℂℍℕℙℚℝℤ"),
];

/// Converts one character. Characters without a styled form are returned unchanged.
dchar convert(dchar c, Style style) nothrow @nogc
{
    const t = &tables[style];
    foreach (i, p; t.plain)
        if (p == c)
            return t.styled[i];
    if (c >= 'A' && c <= 'Z')
        return cast(dchar)(t.upper + (c - 'A'));
    if (c >= 'a' && c <= 'z')
        return cast(dchar)(t.lower + (c - 'a'));
    if (t.digit && c >= '0' && c <= '9')
        return cast(dchar)(t.digit + (c - '0'));
    return c;
}

/// Turns one styled character back into its plain letter or digit.
dchar toPlain(dchar c) nothrow @nogc
{
    if (c < 0x80)
        return c;
    foreach (style; EnumMembers!Style)
        foreach (dchar p; '0' .. 'z' + 1)
            if (convert(p, style) == c && p != c)
                return p;
    return c;
}

/// Converts text.
string convert(const(char)[] text, Style style = Style.script)
{
    auto result = appender!string;
    foreach (dchar c; text)
        result.put(convert(c, style));
    return result[];
}

///
unittest
{
    assert(convert("Hello") == "ℋℯ𝓁𝓁ℴ");
    assert(convert("Café 24", Style.boldScript) == "𝓒𝓪𝓯é 𝟐𝟒");
}

/// Turns styled text back into plain text. Characters such as ½ and ™ stay as they are.
string toPlain(const(char)[] text)
{
    auto result = appender!string;
    foreach (dchar c; text)
        result.put(toPlain(c));
    return result[];
}

///
unittest
{
    assert(toPlain("𝓗𝓮𝓵𝓵𝓸 ½™") == "Hello ½™");
}

unittest
{
    enum sample = "ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdefghijklmnopqrstuvwxyz 0123456789 é ñ ½ ™ 😀";
    foreach (style; EnumMembers!Style)
        assert(sample.convert(style).toPlain == sample);
    assert(toPlain(dchar(0x1D49D)) == 0x1D49D); // an unassigned slot
}
