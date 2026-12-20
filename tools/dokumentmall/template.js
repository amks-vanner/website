// Builds assets/profil/filer/amks-vanner-dokumentmall.docx, the document
// template for Word and Google Docs, from the graphical profile's document
// type scale (§03). Run: `npm install && node template.js` in this folder.
const fs = require('fs');
const { Document, Packer, Paragraph, TextRun, ImageRun, Header, Footer, AlignmentType,
  BorderStyle, PageNumber, TabStopType, LevelFormat } = require('docx');

const F = 'Libre Baskerville';
const VAPENROCK = '1A2238', ROD = 'B21C28', BLACK = '161B2A', GRA = '535A6A';
// The horizontal lockup, 1197 × 331 px. 80 px (21.2 mm) high, the arms,
// which fill 253 of its 331 rows, print at 16.2 mm: just over the
// profile's 16 mm print minimum.
const LOCKUP_HEIGHT = 80;
const lockup = fs.readFileSync(`${__dirname}/../../assets/images/logo/amks-vanner-liggande.png`);

const p = (text, opts = {}) => new Paragraph({ ...opts, children: [new TextRun(text)] });

const doc = new Document({
  creator: 'AMKs Vänner',
  title: 'AMKs Vänner – dokumentmall',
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
      new Paragraph({
        border: { bottom: { style: BorderStyle.SINGLE, size: 12, color: ROD, space: 8 } },
        children: [
          new ImageRun({ type: 'png', data: lockup, transformation: { width: Math.round(LOCKUP_HEIGHT * 1197 / 331), height: LOCKUP_HEIGHT },
            altText: { title: 'AMKs Vänner', description: 'AMKs Vänner', name: 'AMKs Vänner' } }),
          new TextRun({ text: '  ·  Dokumentets namn', font: F, size: 18, color: GRA }),
        ] }),
    ] }) },
    footers: { default: new Footer({ children: [
      new Paragraph({ children: [
        new TextRun({ text: 'AMKs Vänner · amksvanner@gmail.com', font: F, size: 18, color: GRA }),
        new TextRun({ children: ['  ·  Sida ', PageNumber.CURRENT], font: F, size: 18, color: GRA }),
      ] }),
    ] }) },
    children: [
      p('Dokumentets rubrik', { style: 'Title' }),
      p('Datum · Författare', { style: 'Liten' }),
      p('Inledning. Skriv en eller två meningar om vad dokumentet handlar om. Mallens formatmallar följer AMKs Vänners grafiska profil: Libre Baskerville, mörkblå rubriker, fet Rubrik 3 och brödtext i bläck.'),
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
