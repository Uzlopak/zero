//! Parse inline declarations as CSS tokens, including escaped identifiers and
//! semicolons in strings; substring checks would hide unrelated content.
use cssparser::{
    AtRuleParser, CowRcStr, DeclarationParser, ParseError, Parser, ParserInput, ParserState,
    QualifiedRuleParser, RuleBodyItemParser, RuleBodyParser, parse_important,
};

struct Declarations;
type Declaration = (String, String, bool);
impl<'i> DeclarationParser<'i> for Declarations {
    type Declaration = Declaration;
    type Error = ();
    fn parse_value<'t>(
        &mut self,
        name: CowRcStr<'i>,
        input: &mut Parser<'i, 't>,
        _: &ParserState,
    ) -> Result<Declaration, ParseError<'i, ()>> {
        let value = input.expect_ident_cloned()?.to_ascii_lowercase();
        let important = input.try_parse(parse_important).is_ok();
        input.expect_exhausted()?;
        Ok((name.to_ascii_lowercase(), value, important))
    }
}
impl<'i> AtRuleParser<'i> for Declarations {
    type Prelude = ();
    type AtRule = Declaration;
    type Error = ();
}
impl<'i> QualifiedRuleParser<'i> for Declarations {
    type Prelude = ();
    type QualifiedRule = Declaration;
    type Error = ();
}
impl<'i> RuleBodyItemParser<'i, Declaration, ()> for Declarations {
    fn parse_declarations(&self) -> bool {
        true
    }
    fn parse_qualified(&self) -> bool {
        false
    }
}

pub fn hidden(style: &str) -> bool {
    let mut input = ParserInput::new(style);
    let mut parser = Parser::new(&mut input);
    let mut values = std::collections::HashMap::<String, (String, bool)>::new();
    for (name, value, important) in RuleBodyParser::new(&mut parser, &mut Declarations).flatten() {
        if values
            .get(&name)
            .is_none_or(|(_, old_important)| important || !old_important)
        {
            values.insert(name, (value, important));
        }
    }
    values.get("display").is_some_and(|(v, _)| v == "none")
        || values
            .get("visibility")
            .is_some_and(|(v, _)| v == "hidden" || v == "collapse")
        || values
            .get("content-visibility")
            .is_some_and(|(v, _)| v == "hidden")
}
