from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pptx import Presentation
from pptx.dml.color import RGBColor as PptColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.util import Inches as PInches, Pt as PPt

ROOT = Path(__file__).resolve().parent.parent
OUT_DOC = ROOT / 'Rapport_Suivi_Habitudes.docx'
OUT_PPT = ROOT / 'Presentation_Suivi_Habitudes.pptx'
GREEN = '145C4A'; SAGE = 'A8C3B0'; CREAM = 'F7F5EF'; CORAL = 'F28C78'; INK = '24332C'; MUTED = '617168'

def shade(cell, color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd'); shd.set(qn('w:fill'), color); tcPr.append(shd)

def set_cell_text(cell, text, color='24332C', bold=False, size=10):
    cell.text = ''
    p = cell.paragraphs[0]
    r = p.add_run(text); r.bold = bold; r.font.size = Pt(size); r.font.color.rgb = RGBColor.from_string(color)
    cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER

def make_report():
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(.7); section.bottom_margin = Inches(.7)
    section.left_margin = Inches(.8); section.right_margin = Inches(.8)
    normal = doc.styles['Normal']; normal.font.name = 'Aptos'; normal.font.size = Pt(10.5); normal.font.color.rgb = RGBColor.from_string(INK)
    normal.paragraph_format.space_after = Pt(6)
    for name, size, color in [('Title', 27, GREEN), ('Heading 1', 16, GREEN), ('Heading 2', 12, GREEN)]:
        s=doc.styles[name]; s.font.name='Aptos Display'; s.font.size=Pt(size); s.font.bold=True; s.font.color.rgb=RGBColor.from_string(color)
    header = section.header.paragraphs[0]; header.text = 'SUIVI D’HABITUDES  /  PROJET FLUTTER'; header.style='Caption'
    header.runs[0].font.color.rgb = RGBColor.from_string(GREEN)
    footer = section.footer.paragraphs[0]; footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer.add_run('Travail pratique de Programmation Mobile  •  L3 Informatique').font.size = Pt(8)

    p=doc.add_paragraph(); p.paragraph_format.space_before=Pt(55); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    r=p.add_run('RAPPORT DE PROJET'); r.bold=True; r.font.size=Pt(13); r.font.color.rgb=RGBColor.from_string(CORAL)
    p=doc.add_paragraph(style='Title'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('Suivi d’habitudes')
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    r=p.add_run('Application mobile Flutter organisée selon MVVM'); r.font.size=Pt(14); r.font.color.rgb=RGBColor.from_string(MUTED)
    doc.add_paragraph('')
    for name, role in [('LUWANSANGU GRACE', 'Cheffe du groupe'), ('KWAMBO SYLVIA', 'Membre'), ('NKIAMBIYAVANGA URSULA', 'Membre')]:
        p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER
        p.add_run(name).bold=True; p.add_run('  —  '+role)
    p=doc.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(25)
    p.add_run('Sujet 13  |  Programmation Mobile  |  L3 Informatique')
    doc.add_page_break()

    doc.add_heading('Résumé', level=1)
    doc.add_paragraph('Suivi d’habitudes aide l’utilisateur à organiser de petites routines, à les cocher au fil de la journée et à observer sa régularité. L’application propose un accueil quotidien, une gestion des habitudes, un calendrier et une page de statistiques. Elle conserve les données localement avec SharedPreferences et utilise une séparation MVVM.')
    doc.add_heading('1. Objectif et besoin', level=1)
    doc.add_paragraph('Une habitude doit être rapide à enregistrer et facile à reprendre après une journée manquée. Le projet met l’accent sur un suivi quotidien lisible, des objectifs adaptés aux jours choisis et des encouragements qui évitent de culpabiliser l’utilisateur.')
    doc.add_heading('2. Parcours et fonctionnalités', level=1)
    rows=[('Aujourd’hui','Vue de la journée, progression, coches rapides et encouragements.'),('Mes habitudes','Ajout avec validation, catégorie, jours actifs, objectif hebdomadaire, rappel, modification, pause et suppression.'),('Calendrier','Historique mensuel des coches avec marqueurs par couleur.'),('Progrès','Taux hebdomadaire, séries actuelles et records.'),('Rappels','Notification locale quotidienne, permission Android et report ponctuel de 15 minutes.'),('Sauvegarde','Export JSON dans le presse-papiers et restauration par collage du JSON.'),('Apparence','Thème clair ou sombre mémorisé sur l’appareil.')]
    table=doc.add_table(rows=1, cols=2); table.alignment=WD_TABLE_ALIGNMENT.CENTER; table.style='Table Grid'
    for i,txt in enumerate(['Écran / outil','Rôle']): set_cell_text(table.rows[0].cells[i],txt,'FFFFFF',True,10); shade(table.rows[0].cells[i],GREEN)
    for a,b in rows:
        cells=table.add_row().cells; set_cell_text(cells[0],a,bold=True); set_cell_text(cells[1],b)
    doc.add_paragraph('Les rappels sont configurés à l’heure choisie. La planification des jours actifs organise les habitudes dans l’interface ; les rappels récurrents sont actuellement quotidiens lorsqu’une heure est définie.')
    doc.add_heading('3. Architecture MVVM', level=1)
    doc.add_paragraph('Le modèle Habit décrit le nom, la catégorie, les dates cochées, les jours actifs, les jours de repos, l’objectif, la pause et le rappel. Il calcule les séries et les réalisations de la semaine.')
    doc.add_paragraph('HabitsViewModel gère les opérations sur les habitudes et leur persistance. ThemeViewModel gère le choix clair ou sombre et le sauvegarde. Les vues observent les ViewModels et affichent leur état.')
    t=doc.add_table(rows=1, cols=3); t.alignment=WD_TABLE_ALIGNMENT.CENTER; t.style='Table Grid'
    for i,txt in enumerate(['Modèle','ViewModels','Vues']): set_cell_text(t.rows[0].cells[i],txt,'FFFFFF',True); shade(t.rows[0].cells[i],GREEN)
    cells=t.add_row().cells
    for i,txt in enumerate(['lib/models/habit.dart','lib/viewmodels/habits_view_model.dart\nlib/viewmodels/theme_view_model.dart','lib/views/home_page.dart\nlib/views/habits_page.dart\nlib/views/history_page.dart\nlib/views/statistics_page.dart']): set_cell_text(cells[i],txt)
    doc.add_heading('4. Données et règles', level=1)
    doc.add_paragraph('Les habitudes sont encodées en JSON et enregistrées dans SharedPreferences. Les dates suivent le format année-mois-jour. Les jours actifs et les jours de repos sont conservés avec les coches, afin de recharger l’état après fermeture.')
    doc.add_paragraph('La série actuelle tient compte des jours prévus et des jours de repos. Les statistiques comparent les réalisations aux jours planifiés de la semaine. Une habitude en pause conserve son historique.')
    doc.add_heading('5. Tests unitaires', level=1)
    doc.add_paragraph('La commande flutter test exécute cinq tests unitaires : série nulle sans coche, série de plusieurs jours, continuité depuis la veille, calcul des jours planifiés avec repos, puis sérialisation des jours actifs, pauses et repos. Les cinq tests ont passé lors de la dernière exécution.')
    doc.add_heading('6. Installation et exécution', level=1)
    for line in ['flutter pub get','flutter run','flutter test','flutter build apk --release']:
        p=doc.add_paragraph(); p.paragraph_format.left_indent=Inches(.25); r=p.add_run(line); r.font.name='Consolas'; r.font.size=Pt(9.5)
    doc.add_paragraph('L’APK release généré se trouve dans build/app/outputs/flutter-apk/app-release.apk. Android demande l’autorisation de notifications au lancement si l’utilisateur active des rappels.')
    doc.add_heading('7. Conclusion et éléments à compléter', level=1)
    doc.add_paragraph('Le projet couvre les exigences techniques de l’application : Flutter, MVVM, plusieurs écrans, formulaire validé, persistance locale et tests unitaires. Avant la remise, le groupe doit insérer des captures réelles dans le README et ce rapport, créer le dépôt GitHub, publier l’APK dans une Release, installer l’application sur un téléphone et préparer la démonstration. Le présent rapport et le diaporama restent à relire par le groupe avant impression et présentation.')
    doc.add_paragraph('Référence du travail : Énoncé TP Flutter – Programmation Mobile L3, sections 3 à 7.')
    doc.save(OUT_DOC)

def add_text(slide, x,y,w,h,text,size=18,color=INK,bold=False,align=PP_ALIGN.LEFT):
    box=slide.shapes.add_textbox(PInches(x),PInches(y),PInches(w),PInches(h)); tf=box.text_frame; tf.clear(); tf.word_wrap=True
    p=tf.paragraphs[0]; p.alignment=align; r=p.add_run(); r.text=text; r.font.name='Aptos'; r.font.size=PPt(size); r.font.bold=bold; r.font.color.rgb=PptColor.from_string(color)
    return box

def rect(slide,x,y,w,h,fill,round=True):
    s=slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE if round else MSO_SHAPE.RECTANGLE,PInches(x),PInches(y),PInches(w),PInches(h))
    s.fill.solid(); s.fill.fore_color.rgb=PptColor.from_string(fill); s.line.fill.background(); return s

def base_slide(prs,title,kicker='SUIVI D’HABITUDES'):
    s=prs.slides.add_slide(prs.slide_layouts[6]); s.background.fill.solid(); s.background.fill.fore_color.rgb=PptColor.from_string(CREAM)
    add_text(s,.55,.25,12,.25,kicker,10,GREEN,True); add_text(s,.55,.58,12,.6,title,27,GREEN,True)
    rect(s,.55,1.25,.6,.055,CORAL,False)
    add_text(s,.55,7.08,11,.2,'Programmation Mobile  |  L3 Informatique',9,MUTED)
    add_text(s,12.15,7.08,.5,.2,str(len(prs.slides)),9,MUTED,align=PP_ALIGN.RIGHT)
    return s

def make_presentation():
    prs=Presentation(); prs.slide_width=PInches(13.333); prs.slide_height=PInches(7.5)
    # Cover
    s=prs.slides.add_slide(prs.slide_layouts[6]); s.background.fill.solid(); s.background.fill.fore_color.rgb=PptColor.from_string(GREEN)
    rect(s,8.65,0,4.68,7.5,SAGE,False)
    add_text(s,.8,.75,6.8,.3,'PROJET FLUTTER  /  SUJET 13',12,CORAL,True)
    add_text(s,.8,1.55,7.2,1.3,'Suivi\nd’habitudes',38,'FFFFFF',True)
    add_text(s,.85,3.5,6.6,.7,'Une application simple pour planifier, cocher et comprendre ses routines.',18,'E5EEE8')
    add_text(s,.85,5.55,6.8,.9,'LUWANSANGU GRACE (Chef)\nKWAMBO SYLVIA  |  NKIAMBIYAVANGA URSULA',13,'FFFFFF')
    # simple plant art
    stem=s.shapes.add_shape(MSO_SHAPE.LINE_INVERSE,PInches(10.85),PInches(2.2),PInches(.05),PInches(2.2)); stem.line.color.rgb=PptColor.from_string(GREEN); stem.line.width=PPt(5)
    for x,y,rot,c in [(9.85,3.0,315,GREEN),(11.05,2.55,45,GREEN),(10.15,2.2,315,'6F9B7E'),(11.35,3.35,45,'6F9B7E')]:
        leaf=s.shapes.add_shape(MSO_SHAPE.OVAL,PInches(x),PInches(y),PInches(.95),PInches(.48)); leaf.fill.solid(); leaf.fill.fore_color.rgb=PptColor.from_string(c); leaf.line.fill.background(); leaf.rotation=rot
    pot=s.shapes.add_shape(MSO_SHAPE.TRAPEZOID,PInches(10.25),PInches(4.3),PInches(1.25),PInches(.75)); pot.fill.solid(); pot.fill.fore_color.rgb=PptColor.from_string(CORAL); pot.line.fill.background()
    add_text(s,.85,7.08,11,.2,'Travail pratique de Programmation Mobile',9,'E5EEE8')

    s=base_slide(prs,'Le suivi reste rapide et encourage la reprise')
    add_text(s,.65,1.55,5.4,.45,'Le parcours quotidien',19,INK,True)
    steps=[('01','Choisir','Ajouter une habitude et ses jours actifs'),('02','Cocher','Marquer le fait depuis Aujourd’hui'),('03','Comprendre','Consulter calendrier et régularité')]
    for i,(n,h,b) in enumerate(steps):
        y=2.15+i*1.25; rect(s,.65,y,5.3,.98,'FFFFFF'); add_text(s,.9,y+.2,.55,.35,n,14,CORAL,True); add_text(s,1.55,y+.12,1.4,.35,h,16,GREEN,True); add_text(s,3.05,y+.12,2.65,.62,b,13,INK)
    rect(s,6.6,1.55,6.05,4.85,'E5EEE5'); add_text(s,7,1.95,5.3,.4,'La journée en un coup d’œil',18,GREEN,True)
    add_text(s,7,2.75,4.9,.35,'Progression du jour',13,INK,True); rect(s,7,3.3,4.9,.14,'D7E1D9',False); rect(s,7,3.3,3.1,.14,GREEN,False)
    add_text(s,7,3.65,4.9,.4,'2 habitudes réalisées sur 3',13,MUTED)
    for i,(name,cat) in enumerate([('Lire 20 minutes','Études'),('Marcher','Santé'),('Boire de l’eau','Santé')]):
        y=4.25+i*.55; add_text(s,7.05,y,3.5,.3,'☑  '+name,13,INK); add_text(s,10.55,y,1.6,.3,cat,11,GREEN)
    add_text(s,.7,6.55,11.8,.35,'Maquette illustrative : remplacer par une capture réelle pour la remise finale.',11,MUTED)

    s=base_slide(prs,'Quatre onglets donnent accès aux actions courantes')
    nav=[('Aujourd’hui','Cocher et voir la progression',GREEN),('Mes habitudes','Ajouter, modifier, pauser', '6F9B7E'),('Calendrier','Lire l’historique',CORAL),('Progrès','Comparer les résultats', '24332C')]
    for i,(a,b,c) in enumerate(nav):
        x=.65+i*3.15; rect(s,x,1.75,2.85,3.6,'FFFFFF'); rect(s,x,1.75,2.85,.15,c,False)
        add_text(s,x+.22,2.25,2.45,.6,a,18,GREEN,True); add_text(s,x+.22,3.15,2.4,1,b,14,INK)
        add_text(s,x+.22,4.65,2.4,.45,['Coche en un geste','Choisis les jours','Repère les repos','Suis les séries'][i],12,MUTED)
    add_text(s,.75,5.8,11.7,.7,'Menu ⋮ : mode clair/sombre, export JSON et restauration. Les rappels peuvent être reportés de 15 minutes.',15,INK)

    s=base_slide(prs,'Les habitudes suivent le rythme de la personne')
    items=[('Jours actifs','Planifier une routine certains jours de la semaine.'),('Jour de repos','Exclure aujourd’hui du calendrier prévu.'),('Pause','Mettre une habitude en pause sans perdre son historique.'),('Objectif','Comparer les coches aux jours programmés.'),('Encouragement','Féliciter la constance et la reprise sans sanction.')]
    y=1.62
    for i,(a,b) in enumerate(items):
        rect(s,.7,y,11.9,.82,'FFFFFF'); rect(s,.7,y,.12,.82,[GREEN,'6F9B7E',CORAL,GREEN,'6F9B7E'][i],False)
        add_text(s,1.05,y+.18,2.1,.35,a,15,GREEN,True); add_text(s,3.1,y+.13,8.9,.48,b,14,INK); y+=.98

    s=base_slide(prs,'MVVM sépare les données, les règles et les écrans')
    cols=[('MODEL','Habit','Dates cochées\nJours actifs\nSéries et objectifs'),('VIEWMODEL','HabitsViewModel\nThemeViewModel','Sauvegarde locale\nActions et calculs\nPréférence de thème'),('VIEWS','4 onglets','Aujourd’hui\nHabitudes\nCalendrier et progrès')]
    for i,(a,b,c) in enumerate(cols):
        x=.75+i*4.15; rect(s,x,1.8,3.65,3.3,'FFFFFF'); rect(s,x,1.8,3.65,.55,GREEN if i!=1 else '6F9B7E',False)
        add_text(s,x+.18,1.9,3.25,.3,a,12,'FFFFFF',True,PP_ALIGN.CENTER)
        add_text(s,x+.3,2.65,3.05,.7,b,17,GREEN,True,PP_ALIGN.CENTER)
        add_text(s,x+.3,3.55,3.05,1.25,c,13,INK,align=PP_ALIGN.CENTER)
        if i<2:
            sh=s.shapes.add_shape(MSO_SHAPE.RIGHT_ARROW,PInches(x+3.72),PInches(3.05),PInches(.38),PInches(.5)); sh.fill.solid(); sh.fill.fore_color.rgb=PptColor.from_string(CORAL); sh.line.fill.background()
    add_text(s,.85,5.65,11.5,.65,'Dossiers : lib/models, lib/viewmodels, lib/views. SharedPreferences conserve les données sur le téléphone.',15,INK)

    s=base_slide(prs,'Huit tests vérifient les règles et le profil')
    tests=['Série nulle sans coche et calcul sur plusieurs jours','Continuité de la série depuis la veille','Jours planifiés et repos pris en compte','Sérialisation des jours actifs, pauses et repos','Profil : prénom enregistré et modifiable','Accueil personnalisé et parcours de première ouverture']
    for i,t in enumerate(tests):
        y=1.65+i*.72; add_text(s,.9,y,.45,.38,'✓',18,GREEN,True); add_text(s,1.5,y,10.7,.42,t,16,INK)
    rect(s,.9,5.55,5.7,.76,GREEN); add_text(s,1.15,5.72,5.2,.34,'Résultat observé : 8 tests passés',16,'FFFFFF',True)
    add_text(s,7.1,5.62,5.2,.65,'Commande de démonstration\nflutter test',14,INK,True)

    s=base_slide(prs,'La démonstration suit un chemin simple')
    demo=['Ouvrir Aujourd’hui et montrer la progression','Ajouter une habitude avec jours actifs et catégorie','Cocher une habitude puis voir le message positif','Ouvrir le calendrier et la page Progrès','Basculer clair/sombre puis montrer le rappel','Lancer flutter test et présenter le dossier APK']
    for i,t in enumerate(demo):
        x=.75+(i%2)*6.15; y=1.65+(i//2)*1.18
        rect(s,x,y,5.65,.88,'FFFFFF'); add_text(s,x+.2,y+.22,.5,.32,f'{i+1:02}',13,CORAL,True); add_text(s,x+.85,y+.15,4.5,.52,t,13,INK)
    add_text(s,.8,5.55,11.9,.9,'À finaliser : captures réelles, dépôt et Release GitHub, installation sur téléphone et répétition de la démonstration.',14,GREEN,True)
    add_text(s,.8,6.55,11.5,.3,'Projet étudiant : dates intermédiaires à confirmer avec l’enseignant.',10,MUTED)
    prs.save(OUT_PPT)

if __name__ == '__main__':
    make_report(); make_presentation()
    print(OUT_DOC); print(OUT_PPT)

