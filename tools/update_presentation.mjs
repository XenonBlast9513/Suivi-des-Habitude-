import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
import fs from "node:fs/promises";
import path from "node:path";
const require = createRequire(path.join(process.env.RUNTIME_NODE_MODULES, "package.json"));
const { FileBlob, PresentationFile } = await import(pathToFileURL(require.resolve("@oai/artifact-tool")).href);
const root = process.cwd();
const deck = await PresentationFile.importPptx(await FileBlob.load(path.join(root,"Presentation_Suivi_Habitudes.pptx")));
const replacements = [
 ["Huit tests vérifient les règles et le profil","15 tests vérifient les règles et le profil"],
 ["Série nulle sans coche et calcul sur plusieurs jours","Séries et statistiques sur les jours planifiés"],
 ["Continuité de la série depuis la veille","Continuité et jours de repos"],
 ["Jours planifiés et repos pris en compte","Rappels aux jours choisis et horaires"],
 ["Sérialisation des jours actifs, pauses et repos","Validation des sauvegardes JSON"],
 ["Profil : prénom enregistré et modifiable","Profil, thème et stockage local"],
 ["Accueil personnalisé et parcours de première ouverture","Formulaires et navigation"],
 ["Résultat observé : 8 tests passés","Résultat observé : 15 tests passés"],
 ["Maquette illustrative : remplacer par une capture réelle pour la remise finale.","Exemple illustratif du suivi quotidien."],
 ["Basculer clair/sombre puis montrer le rappel","Basculer le thème et montrer le rappel"],
 ["À finaliser : captures réelles, dépôt et Release GitHub, installation sur téléphone et répétition de la démonstration.","Avant l’exposé : installer la nouvelle version, vérifier un rappel sur le téléphone et répéter la démonstration."]
];
for (const slide of deck.slides.items) {
  for (const shape of slide.shapes.items) {
    for (const [oldText,newText] of replacements) {
      if (String(shape.text).includes(oldText)) shape.text.replace(oldText,newText);
    }
  }
}
const slide = deck.slides.add({width:1280,height:720});
slide.background.fill="#F7F5EF";
function label(text,x,y,w,h,size) {
 const b=slide.shapes.add({geometry:"textbox",position:{left:x,top:y,width:w,height:h},fill:"none"});
 b.text=text; b.text.style={fontSize:size,color:"#145C4A",bold:true};
}
label("L’application sur téléphone",55,30,1100,55,"30pt");
for (const [i,file,caption] of [[0,"accueil-clair.jpg","Accueil"],[1,"habitudes-avec-creation.jpg","Habitudes"],[2,"progres-avec-objectif.jpg","Progrès"]]) {
 const bytes=await fs.readFile(path.join(root,"docs","captures",file));
 slide.images.add({blob:bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),
   contentType:"image/jpeg",alt:caption,fit:"contain",position:{left:110+i*390,top:100,width:250,height:520}});
 label(caption,110+i*390,635,250,35,"16pt");
}
await fs.mkdir(path.join(root,".flutter_tmp","ppt"),{recursive:true});
const pptx=await PresentationFile.exportPptx(deck);
await pptx.save(path.join(root,".flutter_tmp","ppt","updated.pptx"));
