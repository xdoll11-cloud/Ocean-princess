#!/usr/bin/env python3
"""Génère les PDF des documents SOLSTICE (docs/*.md -> pdf/*.pdf)."""
import re, glob, os
from fpdf import FPDF

def sanitize(s):
    repl = {
        '’':"'", '‘':"'", '“':'"', '”':'"', '—':'-', '–':'-', '…':'...',
        '→':'->', '·':'.', '×':'x', '≥':'>=', '≤':'<=', '​':'', '\u00a0':' ',
        '🏆':'[TROPHEE]', '🥉':'[BRONZE]', '🥈':'[ARGENT]', '🥇':'[OR]', '🌑':'[LUNE]',
        '⛏️':'[PICOISE]', '⛏':'[PICOSE]', '🍄':'[PIX]', '🏮':'[LANTERNE]', '🔥':'[FLAMME]',
    }
    for k,v in repl.items(): s = s.replace(k,v)
    return s.encode('latin-1','replace').decode('latin-1')

class PDF(FPDF):
    def header(self):
        self.set_font('Helvetica','I',8); self.set_text_color(120,120,140)
        self.cell(0,6,'SOLSTICE - Les Cinq Profondeurs  ·  document de validation',0,1,'R')
        self.ln(2)
    def footer(self):
        self.set_y(-14); self.set_font('Helvetica','I',8); self.set_text_color(120,120,140)
        self.cell(0,8,f'Page {self.page_no()}/{{nb}}',0,0,'C')

def md2pdf(src, dst, title):
    pdf = PDF(); pdf.alias_nb_pages(); pdf.set_auto_page_break(True, margin=18)
    pdf.add_page(); pdf.set_margins(18,14,18)
    pdf.set_font('Helvetica','B',19); pdf.set_text_color(30,30,40)
    pdf.multi_cell(0,9,sanitize(title)); pdf.ln(2)
    pdf.set_draw_color(242,182,60); pdf.set_line_width(0.8)
    pdf.line(18,pdf.get_y(),192,pdf.get_y()); pdf.ln(4)
    for raw in open(src, encoding='utf-8').read().split('\n'):
        line = raw.rstrip()
        if not line.strip():
            pdf.ln(2.2); continue
        if line.startswith('---') and set(line.strip())<= {'-'}:
            pdf.ln(1.5); continue
        m = re.match(r'^(#{1,4})\s+(.*)', line)
        if m:
            lvl, txt = len(m.group(1)), m.group(2)
            sizes={1:15,2:12.5,3:11,4:10}
            pdf.ln(1.5); pdf.set_font('Helvetica','B',sizes.get(lvl,10))
            pdf.set_text_color(*(40,40,80) if lvl<=2 else (60,60,90))
            pdf.set_x(18);pdf.multi_cell(0,6.2,sanitize(re.sub(r'\*\*|`|>','',txt)))
            pdf.set_text_color(35,35,45); pdf.ln(0.6); continue
        if line.lstrip().startswith('|'):
            cells=[c.strip() for c in line.strip().strip('|').split('|')]
            if all(set(c)<=set(':- ') for c in cells): continue
            pdf.set_font('Helvetica','',7.6)
            w = 172/len(cells)
            for c in cells:
                pdf.cell(w, 5.2, sanitize(re.sub(r'\*\*|`','',c))[:44], 1)
            pdf.ln(); continue
        plain = sanitize(re.sub(r'\*\*(.+?)\*\*', r'\1', line))
        if plain.lstrip().startswith('>'):
            pdf.set_font('Helvetica','I',9.5); pdf.set_text_color(90,90,120)
            pdf.set_x(18);pdf.multi_cell(0,5.2,"    "+plain.lstrip('> ').strip()); pdf.set_text_color(35,35,45); continue
        bullet = plain.lstrip().startswith(('- ','* '))
        txt = plain.lstrip()[2:] if bullet else plain
        pdf.set_font('Helvetica', '' , 9.5)
        if bullet: pdf.cell(5,5.2,"-"); pdf.set_x(23); pdf.multi_cell(0,5.2,txt)
        else: pdf.set_x(18); pdf.multi_cell(0,5.2,txt)
    pdf.output(dst)
    print('PDF OK ->', dst)

os.makedirs('pdf', exist_ok=True)
jobs=[('docs/CHOIX.md','pdf/SOLSTICE_7_CHOIX_NARRATIFS.pdf','SOLSTICE - ARBRES DE CHOIX NARRATIFS (v1.0 - a valider)'),
      ('docs/HISTOIRE.md','pdf/SOLSTICE_1_HISTOIRE.pdf','SOLSTICE - BIBLE NARRATIVE (v1.0 - valide)'),
      ('docs/GDD.md','pdf/SOLSTICE_2_GDD.pdf','SOLSTICE - GAME DESIGN DOCUMENT (v1.0 - valide)'),
      ('docs/RECOMPENSES.md','pdf/SOLSTICE_3_RECOMPENSES.pdf','SOLSTICE - SYSTEME DE RECOMPENSES (v1.0 - valide)'),
      ('docs/DA.md','pdf/SOLSTICE_5_DIRECTION_ARTISTIQUE.pdf','SOLSTICE - DIRECTION ARTISTIQUE (v1.0 - a valider)'),
      ('docs/TESTS.md','pdf/SOLSTICE_6_PROTOCOLE_DE_TESTS.pdf','SOLSTICE - PROTOCOLE DE TESTS (v1.0 - a valider)'),
      ('docs/ROADMAP.md','pdf/SOLSTICE_4_ROADMAP_VALIDATION.pdf','SOLSTICE - ROADMAP DE DEVELOPPEMENT ET VALIDATION (v1.0)')]
for s,d,t in jobs: md2pdf(s,d,t)
