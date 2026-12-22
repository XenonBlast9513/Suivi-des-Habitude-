from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT=Path(__file__).resolve().parent.parent
OUT=ROOT/'Cahier_des_charges_Suivi_Habitudes.docx'
GREEN='145C4A'; SAGE='E5EEE5'; CORAL='F28C78'; INK='24332C'; MUTED='617168'

def set_cell(cell,text,bold=False,color=INK,size=9):
    cell.text=''; p=cell.paragraphs[0]; r=p.add_run(text); r.bold=bold; r.font.name='Aptos'; r.font.size=Pt(size); r.font.color.rgb=RGBColor.from_string(color); cell.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
def shade(cell,color):
    e=OxmlElement('w:shd'); e.set(qn('w:fill'),color); cell._tc.get_or_add_tcPr().append(e)
def table(doc,headers,rows):
    t=doc.add_table(rows=1,cols=len(headers)); t.style='Table Grid'; t.alignment=WD_TABLE_ALIGNMENT.CENTER
    for i,v in enumerate(headers): set_cell(t.rows[0].cells[i],v,True,'FFFFFF',9); shade(t.rows[0].cells[i],GREEN)
    for row in rows:
        cells=t.add_row().cells
        for i,v in enumerate(row): set_cell(cells[i],v,i==0)
    return t
def bullet(doc,text): doc.add_paragraph(text,style='List Bullet')

def build():
    d=Document(); sec=d.sections[0]; sec.top_margin=Inches(.65); sec.bottom_margin=Inches(.65); sec.left_margin=Inches(.75); sec.right_margin=Inches(.75)
    n=d.styles['Normal']; n.font.name='Aptos'; n.font.size=Pt(10); n.font.color.rgb=RGBColor.from_string(INK); n.paragraph_format.space_after=Pt(5)
    for name,size in [('Title',26),('Heading 1',15),('Heading 2',11.5)]:
        st=d.styles[name]; st.font.name='Aptos Display'; st.font.size=Pt(size); st.font.bold=True; st.font.color.rgb=RGBColor.from_string(GREEN)
    h=sec.header.paragraphs[0]; h.text='CAHIER DES CHARGES  /  SUIVI D’HABITUDES'; h.runs[0].font.color.rgb=RGBColor.from_string(GREEN)
    f=sec.footer.paragraphs[0]; f.alignment=WD_ALIGN_PARAGRAPH.CENTER; f.add_run('Programmation Mobile  •  L3 Informatique').font.size=Pt(8)
    p=d.add_paragraph(); p.paragraph_format.space_before=Pt(36); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; r=p.add_run('CAHIER DES CHARGES'); r.bold=True; r.font.size=Pt(13); r.font.color.rgb=RGBColor.from_string(CORAL)
    p=d.add_paragraph(style='Title'); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('Suivi d’habitudes')
    p=d.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run('Application mobile Flutter  |  Sujet 13  |  Version fondée sur le projet actuel')
    d.add_paragraph('')
    for who,role in [('LUWANSANGU GRACE','Cheffe du groupe'),('KWAMBO SYLVIA','Membre'),('NKIAMBIYAVANGA URSULA','Membre')]:
        p=d.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.add_run(who).bold=True; p.add_run('  —  '+role)
    p=d.add_paragraph(); p.alignment=WD_ALIGN_PARAGRAPH.CENTER; p.paragraph_format.space_before=Pt(18); p.add_run('Date de référence du TP : 22 décembre 2026')
    d.add_page_break()

    d.add_heading('1. Présentation du projet',1)
    d.add_paragraph('Intitulé : Suivi d’habitudes. Le projet est une application Android développée en Flutter et Dart dans le cadre du TP de Programmation Mobile L3. Elle aide une personne à définir des routines, à cocher les actions réalisées et à suivre sa régularité. Les données restent enregistrées sur le téléphone.')
    d.add_heading('2. Problématique',1)
    d.add_paragraph('Les personnes qui veulent instaurer une routine peuvent oublier leurs objectifs, perdre le fil de leur progression ou abandonner après un jour manqué. Le projet doit rendre le suivi simple, permettre des rythmes différents selon les habitudes et présenter les progrès sans culpabilisation.')
    d.add_heading('3. Objectifs',1)
    d.add_heading('Objectif général',2)
    d.add_paragraph('Fournir une application mobile accessible qui permet de suivre des habitudes personnelles et de visualiser les progrès dans le temps.')
    d.add_heading('Objectifs spécifiques',2)
    for x in ['Créer, modifier, mettre en pause et supprimer une habitude.','Planifier une habitude sur certains jours et enregistrer les jours de repos.','Cocher les habitudes prévues depuis un écran quotidien.','Calculer les séries, afficher l’historique et les statistiques hebdomadaires.','Proposer des rappels, un thème clair ou sombre et un accueil personnalisé.','Conserver les informations localement et permettre une sauvegarde JSON.'] : bullet(d,x)
    d.add_heading('4. Périmètre',1)
    table(d,['Inclus dans le projet','Hors périmètre actuel'],[
        ('Application Android Flutter, quatre onglets, stockage local, rappels locaux, thème clair/sombre, identité locale, export et restauration JSON.','Compte en ligne, synchronisation entre appareils, services cloud, partage social, widgets Android et intégration avec des applications de santé.'),
        ('Gestion d’habitudes personnelles avec catégories, jours planifiés, repos et pause.','Conseils médicaux, traitement de données de santé, recommandations automatiques ou analyse de comportement.')])
    d.add_heading('5. Besoins fonctionnels',1)
    req=[('F01','Identité','Au premier lancement, demander un prénom ou pseudo non vide, le retenir localement, l’afficher sur l’accueil et permettre sa modification.'),
      ('F02','Navigation','Donner accès aux onglets Aujourd’hui, Mes habitudes, Calendrier et Progrès via une navigation inférieure.'),
      ('F03','Création','Valider le nom, permettre le choix d’une catégorie/couleur, des jours actifs, de l’objectif hebdomadaire et d’une heure de rappel.'),
      ('F04','Modification/suppression','Modifier le nom, la catégorie, les objectifs et les options d’une habitude ; supprimer une habitude.'),
      ('F05','Suivi du jour','Cocher ou décocher une habitude planifiée et afficher un retour d’encouragement.'),
      ('F06','Repos et pause','Exclure un jour comme repos, ou suspendre/reprendre une habitude en conservant son historique.'),
      ('F07','Calculs','Afficher progression de la journée, séries actuelles et meilleures séries, coches et jours prévus de la semaine.'),
      ('F08','Historique','Afficher les dates cochées dans un calendrier mensuel avec une couleur par catégorie/habitude.'),
      ('F09','Rappels','Demander l’autorisation de notification, planifier un rappel local et offrir un report de 15 minutes.'),
      ('F10','Thème','Basculer entre clair et sombre et mémoriser la préférence.'),
      ('F11','Sauvegarde','Copier un export JSON et restaurer des données depuis un JSON collé dans l’application.')]
    table(d,['ID','Besoin','Comportement attendu'],req)
    d.add_heading('6. Besoins non fonctionnels',1)
    table(d,['Domaine','Exigence'],[
      ('Fiabilité','Valider les entrées, garder les données après redémarrage et tester les règles principales.'),
      ('Performance','Afficher les écrans sans réseau et traiter les listes locales de manière fluide pour un usage personnel.'),
      ('Sécurité et vie privée','Ne demander qu’un prénom/pseudo. Les habitudes restent localement sur l’appareil. Aucune synchronisation distante n’est prévue.'),
      ('Maintenabilité','Séparer modèles, ViewModels, vues et service de notifications.'),
      ('Accessibilité','Employer des libellés lisibles, des contrôles identifiables et un contraste adapté aux deux thèmes.'),
      ('Compatibilité','Compiler pour Android et demander l’autorisation de notifications selon la version du système.')])
    d.add_paragraph('Limite de protection : SharedPreferences conserve les données dans l’espace de l’application, mais le projet ne met pas en place de chiffrement applicatif ni de sauvegarde cloud.')
    d.add_heading('7. Contraintes',1)
    table(d,['Type','Contrainte retenue'],[
      ('Technique','Flutter/Dart, MVVM, SharedPreferences, notifications locales, build Android release.'),
      ('Matériel','Un ordinateur avec Flutter/Android SDK pour construire, puis un appareil Android ou un émulateur pour valider la démonstration.'),
      ('Budget','Aucun budget logiciel ou service payant n’est défini dans le TP. L’application fonctionne sans service cloud.'),
      ('Délai','L’énoncé fixe l’exposition au mardi 22 décembre 2026. Le groupe doit confirmer avec le cours les modalités de remise si le calendrier a changé.'),
      ('Publication','Dépôt GitHub accessible à l’enseignant et APK placé dans une Release GitHub, selon l’énoncé.')])
    d.add_heading('8. Environnement technique',1)
    table(d,['Élément','Choix'],[
      ('Langage et framework','Dart, Flutter'),('Plateforme cible','Android'),('Architecture','MVVM'),
      ('Persistance','SharedPreferences avec sérialisation JSON'),('Notifications','flutter_local_notifications et timezone'),
      ('Tests','flutter_test, huit tests unitaires/widget actuels'),('Build','flutter build apk --release'),
      ('Développement','Android Studio, Flutter SDK, Android SDK/NDK')])
    d.add_heading('9. Planning',1)
    d.add_paragraph('Les dates intermédiaires n’étant pas précisées par l’énoncé, le planning indique les phases sans inventer de dates. La date officielle de l’exposition est celle donnée dans le TP.')
    table(d,['Phase','Travaux','État au moment de ce document'],[
      ('1. Analyse','Lire l’énoncé et choisir le sujet 13.','Réalisée'),
      ('2. Conception','Définir MVVM, le modèle et les parcours.','Réalisée'),
      ('3. Développement','Créer les écrans, données locales, rappels, thèmes et sauvegarde.','Réalisée dans le projet actuel'),
      ('4. Vérification','Lancer tests et compiler l’APK release.','Tests passés, APK compilé. Essai sur téléphone à faire.'),
      ('5. Finalisation','Captures, dépôt/Release GitHub, rapport, diaporama, installation et répétition.','À terminer par le groupe avant la remise/exposition')])
    d.add_heading('10. Livrables',1)
    for x in ['Code source Flutter organisé selon MVVM.','README avec membres, sujet, captures réelles et instructions de lancement.','APK release téléchargeable depuis une Release GitHub.','Rapport écrit imprimé.','Présentation PowerPoint pour l’exposé.','Application installée sur un téléphone pour la démonstration.','Lien GitHub communiqué à l’enseignant.'] : bullet(d,x)
    d.add_heading('11. Critères de validation',1)
    for x in ['Le formulaire refuse un nom vide et donne une indication à l’utilisateur.','L’identité, les habitudes et le thème restent mémorisés après fermeture.','L’utilisateur peut créer, modifier, supprimer, pauser et reprendre une habitude.','La coche du jour se retrouve dans l’historique et les statistiques.','Les jours planifiés et repos sont représentés de façon cohérente.','Les rappels demandent l’autorisation système et arrivent à l’heure configurée.','Les tests `flutter test` passent et `flutter build apk --release` produit un APK.','Le groupe démontre les quatre onglets, l’architecture et les tests.','Le dépôt, le README, les captures et les livrables de remise sont accessibles à l’enseignant.'] : bullet(d,x)
    d.add_heading('12. Règles à confirmer avant remise',1)
    d.add_paragraph('Dans le code actuel, les jours actifs servent à planifier les habitudes affichées. Les rappels récurrents sont configurés à l’heure choisie et leur répétition n’est pas encore limitée aux seuls jours actifs. Le meilleur score de série et le rapport entre l’objectif choisi et les jours planifiés doivent être montrés pendant la démonstration afin que le groupe confirme que leur interprétation correspond aux attentes du cours.')
    d.add_paragraph('Base du cahier des charges : Énoncé TP Flutter – Programmation Mobile L3, sujet 13 et exigences communes.')
    d.save(OUT); print(OUT)

if __name__=='__main__': build()
