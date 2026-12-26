from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH

root = Path(__file__).resolve().parent.parent

def replace_paragraph(p, value):
    if p.runs:
        p.runs[0].text = value
        for r in p.runs[1:]:
            r.text = ''
    else:
        p.add_run(value)

def replace_cells(doc, pairs):
    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for p in cell.paragraphs:
                    for old, new in pairs:
                        if old in p.text:
                            replace_paragraph(p, p.text.replace(old, new))

report = root / 'Rapport_Suivi_Habitudes.docx'
d = Document(report)
changes = {
    14: 'Les rappels sont programmés aux jours sélectionnés et à l’heure choisie. Android peut différer leur livraison selon ses réglages d’économie d’énergie. Un bandeau signale les échecs de programmation.',
    17: 'HabitsViewModel gère les opérations et la persistance. ThemeViewModel mémorise le thème et ProfileViewModel conserve le prénom. Les vues observent ces ViewModels.',
    20: 'Les séries suivent les jours prévus et ignorent les jours de repos. Une journée prévue manquée interrompt la série. Les statistiques comparent les coches aux jours planifiés de la semaine. Les habitudes en pause sont exclues du total hebdomadaire.',
    22: 'La commande flutter test a réussi avec 15 tests. Les scénarios couvrent les séries, le calendrier hebdomadaire, les jours de rappel, la validation des sauvegardes JSON, les formulaires et le profil. La restauration valide toute la sauvegarde avant de remplacer les données.',
    28: 'L’APK release se trouve dans build/app/outputs/flutter-apk/app-release.apk. Android demande l’autorisation de notification. Les rappels sont locaux et leur livraison peut être différée par le système.',
    30: 'Le projet propose Flutter, MVVM, la persistance locale et les parcours de suivi. Avant l’exposition, installer la nouvelle version sur le téléphone de démonstration, vérifier un rappel sur un jour sélectionné et préparer la présentation. Le groupe doit ensuite imprimer ce rapport.',
}
for i, value in changes.items():
    replace_paragraph(d.paragraphs[i], value)
replace_cells(d, [('Notification locale quotidienne, permission Android et report ponctuel de 15 minutes.', 'Notifications locales aux jours choisis, permission Android, signalement des échecs et report de 15 minutes.')])
d.add_page_break()
d.add_heading('Annexe — Captures de l’application', 1)
d.add_paragraph('Captures de l’interface fournies par le groupe. Les écrans illustrent les parcours de suivi.')
table = d.add_table(rows=1, cols=3)
for cell, file, caption in zip(table.rows[0].cells,
        ['accueil-clair.jpg', 'habitudes-avec-creation.jpg', 'progres-avec-objectif.jpg'],
        ['Accueil', 'Création et habitudes', 'Progrès']):
    p = cell.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run().add_picture(str(root / 'docs' / 'captures' / file), width=Inches(1.8))
    p = cell.add_paragraph(caption)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
d.save(report)

spec = root / 'Cahier_des_charges_Suivi_Habitudes.docx'
d = Document(spec)
replace_paragraph(d.paragraphs[50],
    'Les rappels suivent les jours actifs et signalent les échecs de programmation. '
    'Le système Android peut différer leur livraison. Les séries ignorent les jours de repos '
    'et les jours non planifiés. La restauration vérifie les identifiants, dates et horaires '
    'avant de remplacer les données. La livraison réelle des notifications reste à vérifier sur le téléphone de démonstration.')
replace_paragraph(d.paragraphs[45],
    'Les rappels demandent l’autorisation système, sont programmés aux jours choisis et leur livraison est vérifiée sur le téléphone de démonstration.')
replace_cells(d, [
    ('huit tests unitaires/widget actuels', '15 tests unitaires et widget réussis'),
    ('Tests passés, APK compilé. Essai sur téléphone à faire.', '15 tests réussis. Essai sur téléphone à faire.'),
    ('planifier un rappel local et offrir un report de 15 minutes', 'planifier un rappel local aux jours choisis, signaler un échec et offrir un report de 15 minutes'),
    ('Copier un export JSON et restaurer des données depuis un JSON collé dans l’application.', 'Copier un export JSON et valider les données avant toute restauration depuis un JSON collé.'),
])
d.save(spec)
