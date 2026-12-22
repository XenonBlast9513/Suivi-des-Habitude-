from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

OUT = Path(__file__).resolve().parent.parent / 'Cahier_des_charges_Suivi_Habitudes.docx'
GREEN = '145C4A'; CREAM = 'F7F5EF'; INK = '24332C'; MUTED = '617168'; CORAL = 'F28C78'

def cell_text(cell, value, bold=False, color=INK, size=9.5):
    cell.text=''; p=cell.paragraphs[0]; r=p.add_run(value); r.bold=bold; r.font.name='Aptos'; r.font.size=Pt(size); r.font.color.rgb=RGBColor.from_string(color); cell.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER

def fill(cell, color):
    shd=OxmlElement('w:shd'); shd.set(qn('w:fill'),color); cell._tc.get_or_add_tcPr().append(shd)

def bullet(doc, text):
    doc.add_paragraph(text, style='List Bullet')

def make():
    d=Document(); sec=d.sections[0]; sec.top_margin=Inches(.65); sec.bottom_margin=Inches(.65); sec.left_margin=Inches(.8); sec.right_margin=Inches(.8)
    normal=d.styles['Normal']; normal.font.name='Aptos'; normal.font.size=Pt(10.5); normal.font.color.rgb=RGBColor.from_string(INK); normal.paragraph_format.space_after=Pt(5)
    for st,sz in [('Title',26),('Heading 1',15),('Heading 2',11.5)]:
        x=d.styles[st]; x.font.name='Aptos Display'; x.font.size=Pt(sz); x.font.bold=True; x.font.color.rgb=RGBColor.from_string(GREEN)
    header=sec.header.paragraphs[0]; header.text='CAHIER DES CHARGES  /  SUIVI D’HABITUDES'; header.runs[0].font.color.rgb=RGBColor.from_string(GREEN)
    footer=sec.footer.paragraphs[0]; footer.alignment=WD_ALIGN_PARAGRAPH.CENTER; footer.add_run('Projet Flutter  •  Programmation Mobile L3').font.size=Pt(8)
    p=d.add_paragraph(); p.paragraph_format.space_before=Pt(40); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; r=p.add_run('CAHIER DES CHARGES'); r.bold=True; r.font.size=Pt(13); r.font.color.rgb=RGBColor.from_string(CORAL)
    p=d.add_paragraph(style='Title'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('Suivi d’habitudes')
    p=d.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('Application mobile Flutter  |  Sujet 13  |  Version 1.0')
    d.add_paragraph('')
    for name, role in [('LUWANSANGU GRACE','Cheffe du groupe'),('KWAMBO SYLVIA','Membre'),('NKIAMBIYAVANGA URSULA','Membre')]:
        p=d.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run(name).bold=True; p.add_run('  —  '+role)
    d.add_page_break()
    d.add_heading('1. Présentation du projet',1)
    d.add_paragraph('Le projet consiste à réaliser une application Android de suivi d’habitudes. L’utilisateur crée des habitudes, définit les jours où il souhaite les pratiquer, les coche chaque jour et consulte son historique et sa régularité. Le projet répond au sujet 13 du travail pratique Flutter de Programmation Mobile, promotion L3 Informatique.')
    d.add_heading('2. Objectifs',1)
    for item in ['Permettre un suivi quotidien rapide et facile à comprendre.','Aider l’utilisateur à organiser ses habitudes selon son propre rythme.','Afficher les progrès sans culpabiliser en cas de jour manqué.','Conserver les données localement après fermeture de l’application.','Séparer les données, la logique et l’interface selon MVVM.'] : bullet(d,item)
    d.add_heading('3. Utilisateurs concernés',1)
    d.add_paragraph('L’application vise une personne qui veut suivre des routines personnelles liées, par exemple, à la santé, aux études, au sport ou à ses activités quotidiennes. Le fonctionnement principal ne demande pas de compte ni de connexion Internet.')
    d.add_heading('4. Périmètre fonctionnel',1)
    specs=[
      ('Navigation','Une navigation inférieure donne accès aux onglets Aujourd’hui, Mes habitudes, Calendrier et Progrès.'),
      ('Ajouter','Un formulaire validé exige un nom non vide. L’utilisateur choisit une catégorie, une couleur, des jours actifs, un objectif hebdomadaire et, facultativement, une heure de rappel.'),
      ('Modifier et supprimer','L’utilisateur peut modifier les informations d’une habitude ou la supprimer.'),
      ('Cocher','L’utilisateur peut cocher ou décocher une habitude le jour courant. Un message positif confirme une coche.'),
      ('Jours actifs et repos','Les jours de la semaine définissent le calendrier prévu. L’utilisateur peut marquer un repos pour la date courante.'),
      ('Pause','Une habitude peut être suspendue puis reprise. Son historique est conservé.'),
      ('Séries','L’application calcule la série actuelle et la meilleure série à partir des coches enregistrées.'),
      ('Calendrier','L’historique mensuel représente les jours cochés avec un marqueur de couleur par habitude.'),
      ('Statistiques','La page Progrès présente le taux hebdomadaire, les coches et les jours planifiés par habitude.'),
      ('Rappels','Une notification locale peut être programmée à une heure choisie. Un rappel peut être reporté ponctuellement de 15 minutes.'),
      ('Sauvegarde','L’utilisateur peut exporter les données en JSON dans le presse-papiers, puis restaurer en collant ce JSON.'),
      ('Thème','Un choix dans le menu bascule entre le thème clair et le thème sombre. Le choix est mémorisé.')]
    t=d.add_table(rows=1,cols=2); t.style='Table Grid'; t.alignment=WD_TABLE_ALIGNMENT.CENTER
    for i,v in enumerate(['Fonction','Comportement attendu']): cell_text(t.rows[0].cells[i],v,True,'FFFFFF'); fill(t.rows[0].cells[i],GREEN)
    for a,b in specs:
        c=t.add_row().cells; cell_text(c[0],a,True); cell_text(c[1],b)
    d.add_heading('5. Règles de gestion',1)
    for item in ['Une habitude doit avoir un nom composé d’au moins un caractère non blanc.','Les jours actifs utilisent les valeurs de lundi à dimanche. Une habitude en pause ne compte pas dans la progression du jour.','Un jour marqué comme repos n’est pas considéré comme un échec de l’habitude.','La progression du jour compare les habitudes prévues à celles qui sont cochées.','Les séries s’appuient sur les dates de coche et les jours planifiés.','Les données sont locales et ne sont pas synchronisées entre plusieurs appareils.'] : bullet(d,item)
    d.add_heading('6. Exigences non fonctionnelles',1)
    table=d.add_table(rows=1,cols=2); table.style='Table Grid'; table.alignment=WD_TABLE_ALIGNMENT.CENTER
    for i,v in enumerate(['Domaine','Exigence']): cell_text(table.rows[0].cells[i],v,True,'FFFFFF'); fill(table.rows[0].cells[i],GREEN)
    for a,b in [('Technologie','Flutter et langage Dart.'),('Architecture','MVVM avec models/, viewmodels/ et views/.'),('Persistance','SharedPreferences sur l’appareil.'),('Compatibilité','Android avec autorisation de notifications demandée par le système.'),('Lisibilité','Thèmes clair et sombre, couleurs de catégorie et navigation visible.'),('Tests','Au moins trois tests unitaires pour la règle centrale des séries.')]:
        c=table.add_row().cells; cell_text(c[0],a,True); cell_text(c[1],b)
    d.add_heading('7. Architecture et organisation',1)
    d.add_paragraph('Habit, dans lib/models/habit.dart, contient les informations d’une habitude et les règles de calcul. HabitsViewModel gère les habitudes et leur stockage ; ThemeViewModel garde la préférence d’apparence. Les écrans de lib/views/ affichent l’état et transmettent les actions aux ViewModels. ReminderService encapsule les notifications locales.')
    for item in ['lib/models/ : modèles métier','lib/viewmodels/ : logique d’interface, données et préférences','lib/views/ : accueil et pages Habitudes, Calendrier et Progrès','lib/services/ : rappels locaux','test/ : tests unitaires'] : bullet(d,item)
    d.add_heading('8. Données conservées',1)
    d.add_paragraph('Chaque habitude stocke un identifiant, un nom, une catégorie, une couleur, un objectif, une heure de rappel facultative, un état de pause, des jours actifs, des dates de repos et des dates cochées. Les informations sont encodées en JSON puis conservées dans SharedPreferences.')
    d.add_heading('9. Critères de recette',1)
    checks=['L’application présente au moins deux écrans accessibles.','Le formulaire refuse un nom vide et affiche un message de validation.','Une habitude reste disponible après fermeture puis réouverture.','Une coche datée apparaît dans le calendrier et dans les statistiques.','Les jours actifs et les repos sont reflétés dans la progression.','Le thème choisi reste actif après redémarrage.','Les tests unitaires passent avec flutter test.','flutter build apk --release produit un APK installable sur Android.']
    for x in checks: bullet(d,x)
    d.add_heading('10. Limites et éléments à valider',1)
    d.add_paragraph('Les données restent sur un seul appareil. L’application ne propose pas de compte, de synchronisation distante ni de widget d’écran d’accueil. Les rappels actuels utilisent une répétition quotidienne à l’heure choisie ; leur calendrier n’est pas encore limité aux jours actifs. La validation de la remise doit aussi couvrir les captures d’écran, le dépôt et la Release GitHub, le rapport imprimé, le diaporama et la démonstration sur téléphone.')
    d.add_heading('11. Référence du besoin',1)
    d.add_paragraph('Énoncé TP Flutter – Programmation Mobile L3, sujet 13 et exigences communes des sections 3 à 7.')
    d.save(OUT)

if __name__=='__main__':
    make(); print(OUT)
