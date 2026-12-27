// Builds assets/profil/filer/amks-vanner-dokumentmall.docx, the document
// template for Word and Google Docs, from the graphical profile's document
// type scale (§03). Run: `npm install && node template.js` in this folder.
const fs = require('fs');
const { Document, Packer, Paragraph, TextRun, ImageRun, Header, Footer, AlignmentType,
  BorderStyle, PageNumber, LevelFormat, Table, TableRow, TableCell, WidthType,
  VerticalAlign, TableLayoutType } = require('docx');

const F = 'Libre Baskerville';
const VAPENROCK = '1A2238', ROD = 'B21C28', BLACK = '161B2A', GRA = '535A6A';
// The horizontal lockup, whose arms fill its full height. At 62 px they
// print at 16.4 mm: just over the profile's 16 mm print minimum. The width
// follows from the PNG's own size.
const LOCKUP_HEIGHT = 62;
const lockup = fs.readFileSync(`${__dirname}/../../assets/images/logo/amks-vanner-liggande.png`);
const LOCKUP_WIDTH = Math.round(LOCKUP_HEIGHT * lockup.readUInt32BE(16) / lockup.readUInt32BE(20));

const p = (text, opts = {}) => new Paragraph({ ...opts, children: [new TextRun(text)] });

// Header and footer put their two parts at either margin with a borderless
// table: Google Docs drops right-aligned tab stops when it converts the file.
// A4 is 11906 wide, less the 1300 margins.
const WIDTH = 11906 - 2 * 1300;
const NONE = { style: BorderStyle.NONE, size: 0, color: 'FFFFFF' };
const twoColumns = (left, right, bottom = NONE, verticalAlign = VerticalAlign.BOTTOM, padding = 120) => {
  const cell = (children, width) => new TableCell({
    children, width: { size: width, type: WidthType.DXA }, verticalAlign,
    margins: { top: 0, bottom: padding, left: 0, right: 0 },
    borders: { top: NONE, left: NONE, right: NONE, bottom },
  });
  return new Table({
    width: { size: WIDTH, type: WidthType.DXA }, columnWidths: [WIDTH - 3600, 3600],
    layout: TableLayoutType.FIXED,
    borders: { top: NONE, bottom: NONE, left: NONE, right: NONE, insideHorizontal: NONE, insideVertical: NONE },
    rows: [new TableRow({ children: [cell(left, WIDTH - 3600), cell(right, 3600)] })],
  });
};
const small = (children, alignment = AlignmentType.LEFT) =>
  new Paragraph({ alignment, spacing: { after: 0, line: 280 },
    children: children.map(c => typeof c === 'string' ? new TextRun({ text: c, font: F, size: 18, color: GRA }) : c) });

const doc = new Document({
  creator: 'AMK:s vänner',
  title: 'AMK:s vänner – dokumentmall',
  styles: {
    default: { document: { run: { font: F, size: 22, color: BLACK } } },
    characterStyles: [{ id: 'Hyperlink', name: 'Hyperlink', basedOn: 'DefaultParagraphFont',
      run: { color: ROD, underline: {} } }],
    paragraphStyles: [
      { id: 'Normal', name: 'Normal', run: { font: F, size: 22, color: BLACK },
        paragraph: { spacing: { line: 336, after: 160 } } },
      { id: 'Title', name: 'Title', basedOn: 'Normal', next: 'Normal',
        run: { font: F, size: 52, color: VAPENROCK },
        paragraph: { spacing: { before: 0, after: 240, line: 300 }, keepNext: true } },
      { id: 'Heading1', name: 'heading 1', basedOn: 'Normal', next: 'Normal',
        run: { font: F, size: 40, color: VAPENROCK },
        paragraph: { spacing: { before: 360, after: 160, line: 288 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'heading 2', basedOn: 'Normal', next: 'Normal',
        run: { font: F, size: 30, color: VAPENROCK },
        paragraph: { spacing: { before: 280, after: 120, line: 300 }, keepNext: true, outlineLevel: 1 } },
      { id: 'Heading3', name: 'heading 3', basedOn: 'Normal', next: 'Normal',
        run: { font: F, size: 24, bold: true, color: BLACK },
        paragraph: { spacing: { before: 240, after: 80 }, keepNext: true, outlineLevel: 2 } },
      { id: 'Liten', name: 'Liten text', basedOn: 'Normal', run: { font: F, size: 18, color: GRA } },
    ],
  },
  numbering: { config: [{ reference: 'punkt', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•',
    alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 360, hanging: 260 } } } }] }] },
  sections: [{
    properties: { page: { margin: { top: 1440, bottom: 1300, left: 1300, right: 1300, header: 600, footer: 600 } } },
    headers: { default: new Header({ children: [
      twoColumns(
        [new Paragraph({ spacing: { after: 0 }, children: [
          new ImageRun({ type: 'png', data: lockup, transformation: { width: LOCKUP_WIDTH, height: LOCKUP_HEIGHT },
            altText: { title: 'AMK:s vänner', description: 'AMK:s vänner', name: 'AMK:s vänner' } }),
        ] })],
        [small(['Dokumentets namn'], AlignmentType.RIGHT)],
        { style: BorderStyle.SINGLE, size: 12, color: ROD },
        VerticalAlign.CENTER,
        // The lockup PNG has no margin of its own, so the cell keeps the
        // red line out of the arms' clear space: a quarter of the shield's
        // 14 mm width, 3.5 mm. 240 twips is 4.2 mm.
        240,
      ),
      new Paragraph({ spacing: { after: 0 }, children: [] }),
    ] }) },
    footers: { default: new Footer({ children: [
      twoColumns(
        [small(['AMK:s vänner']), small(['amksvanner@gmail.com'])],
        [small([new TextRun({ children: ['Sida ', PageNumber.CURRENT], font: F, size: 18, color: GRA })], AlignmentType.RIGHT)],
      ),
    ] }) },
    children: [
      p('Dokumentets rubrik', { style: 'Title' }),
      p('Datum', { style: 'Liten', spacing: { after: 0 } }),
      p('Författare', { style: 'Liten' }),
      p('Inledning. Skriv en eller två meningar om vad dokumentet handlar om. Mallens formatmallar följer AMK:s vänners grafiska profil: Libre Baskerville, mörkblå rubriker, fet Rubrik 3 och brödtext i bläck.'),
      p('Rubrik 1', { style: 'Heading1' }),
      p('Brödtext i Normal text: 11 pt med radavstånd 1,4. Använd formatmallarna Rubrik, Rubrik 1–3 och Normal text i stället för att formatera texten för hand, så blir alla dokument enhetliga.'),
      p('Rubrik 2', { style: 'Heading2' }),
      p('Punktlista, första punkten', { numbering: { reference: 'punkt', level: 0 } }),
      p('Punktlista, andra punkten', { numbering: { reference: 'punkt', level: 0 } }),
      p('Rubrik 3', { style: 'Heading3' }),
      p('Mer brödtext. Fet stil används för små rubriker och betoning, aldrig färgad text. Rött används för länkar och för linjen under sidhuvudet.'),
    ],
  }],
});
const out = `${__dirname}/../../assets/profil/filer/amks-vanner-dokumentmall.docx`;
Packer.toBuffer(doc).then(b => fs.writeFileSync(out, b));
