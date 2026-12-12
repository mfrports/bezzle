# Bezzle release notes

<!--
The notes for every version released on the website, newest first, in English, German, French
and Italian: what changed for the people who use Bezzle, in their words. Written with each
release (CLAUDE.md › Releases). Scripts/release.sh refuses a version without its entry, puts the
notes into the update feed, where Sparkle shows them in each Mac's language, and onto the GitHub
release, and copies this file into the website's repository (mfrports/bezzle-web,
src/releases/RELEASE_NOTES.md) for its What's New page, which shows only the versions the feed has.
Scripts/release/notes.py and the website's src/notes.py read exactly this shape, so keep to it:

## <version> · <YYYY-MM-DD>

### en: <Title, one line, ending with a full stop.>

<Lede: one or two sentences.>

- **<Lead.>** <One or two sentences.>

<Optional closing paragraph, e.g. "Also in this update: …">

### de: <Titel.>

<The same in German, written fresh, with "du".>

### fr: <Titre.>

<The same in French, with "tu", like the website.>

### it: <Titolo.>

<The same in Italian, with "tu".>

A release with nothing to show (a fix) gets a title and a lede, no list. No dashes as punctuation
in any language. Comments like this one are ignored.
-->

## 1.10 · 2026-12-12

### en: What you cut out can still be moved, and a picture comes apart in two.

Shapes you combine now stay inside the result, so you can change them whenever you like. And Bezzle can split a picture into its subject and its background, each on a layer of its own.

- **Move what you cut out, afterwards.** Union, Subtract, Intersect and Exclude Overlap keep the shapes you combine. Select the result and drag the hole to move it, or double-click to move, resize, turn or delete each shape inside.
- **Combine them another way at any time.** The new Combined card switches between the four, and Ungroup gives you the shapes back. Shapes you combined before this version stay the paths they are.
- **Split Subject and Background.** Pick a picture and choose it on the Fill card or with a right click. The picture becomes two layers: its subject cut out, and its background filled in where the subject was. Move the subject, blur the background or put text between the two. Bezzle makes up what was behind the subject from the rest of the picture, and all of it happens on your Mac.

Split Subject and Background is on the Mac for now, where right-click menus also show their longest entries whole. On Windows, a shape subtracted from the middle of another now leaves its hole, which was filled in before.

### de: Was du ausschneidest, lässt sich noch verschieben, und ein Bild wird zu zwei Ebenen.

Formen, die du kombinierst, bleiben jetzt im Ergebnis erhalten, und du kannst sie jederzeit ändern. Außerdem trennt Bezzle in einem Bild das Motiv vom Hintergrund, jedes auf seiner eigenen Ebene.

- **Verschiebe im Nachhinein, was du ausgeschnitten hast.** Vereinen, Subtrahieren, Schnittmenge bilden und Überlappung ausschließen behalten die Formen, die du kombinierst. Wähle das Ergebnis aus und zieh am Loch, um es zu verschieben. Mit einem Doppelklick kommst du hinein und kannst jede Form verschieben, drehen, löschen oder in der Größe ändern.
- **Kombiniere sie jederzeit anders.** Die neue Karte Kombiniert wechselt zwischen den vier Arten, und Gruppierung aufheben gibt dir die Formen zurück. Was du vor dieser Version kombiniert hast, bleibt der Pfad, der es ist.
- **Motiv und Hintergrund trennen.** Den Befehl findest du auf der Karte Füllung eines Bildes und mit einem Rechtsklick. Aus dem Bild werden zwei Ebenen: das freigestellte Motiv und der Hintergrund, aufgefüllt, wo das Motiv war. Verschiebe das Motiv, zeichne den Hintergrund weich oder setz Text dazwischen. Was hinter dem Motiv war, ergänzt Bezzle aus dem Rest des Bildes, und alles geschieht auf deinem Mac.

Motiv und Hintergrund trennen gibt es vorerst auf dem Mac. Dort zeigen Menüs beim Rechtsklick jetzt auch ihre längsten Einträge ganz. Unter Windows hinterlässt eine Form, die du mitten aus einer anderen ausschneidest, jetzt ihr Loch. Bisher blieb es gefüllt.

### fr: Ce que tu découpes peut encore bouger, et une image se sépare en deux.

Les formes que tu combines restent maintenant dans le résultat, et tu peux les modifier quand tu veux. Bezzle sait aussi séparer le sujet d’une image de son arrière-plan, chacun sur son calque.

- **Déplace après coup ce que tu as découpé.** Réunir, Soustraire, Intersection et Exclure le chevauchement gardent les formes que tu combines. Sélectionne le résultat et fais glisser le trou pour le déplacer, ou double-clique pour déplacer, redimensionner, tourner ou supprimer chaque forme à l’intérieur.
- **Combine-les autrement quand tu veux.** La nouvelle carte Combiné passe de l’une à l’autre des quatre façons, et Dissocier te rend les formes. Ce que tu as combiné avant cette version reste le tracé qu’il est.
- **Séparer le sujet et l’arrière-plan.** Tu trouves cette commande sur la carte Remplissage d’une image et avec un clic droit. L’image devient deux calques : le sujet détouré, et l’arrière-plan complété là où était le sujet. Déplace le sujet, rends l’arrière-plan flou ou glisse du texte entre les deux. Ce qui était derrière le sujet, Bezzle l’invente à partir du reste de l’image, et tout se passe sur ton Mac.

Séparer le sujet et l’arrière-plan est sur le Mac pour l’instant, où les menus du clic droit montrent aussi leurs entrées les plus longues en entier. Sous Windows, une forme soustraite au milieu d’une autre laisse maintenant son trou, qui restait rempli jusqu’ici.

### it: Ciò che ritagli si può ancora spostare, e un’immagine si divide in due.

Le forme che combini ora restano dentro il risultato, e puoi cambiarle quando vuoi. Bezzle sa anche separare il soggetto di un’immagine dal suo sfondo, ciascuno sul proprio livello.

- **Sposta anche dopo ciò che hai ritagliato.** Unisci, Sottrai, Interseca ed Escludi sovrapposizione conservano le forme che combini. Seleziona il risultato e trascina il foro per spostarlo, oppure fai doppio clic per spostare, ridimensionare, ruotare o eliminare ogni forma all’interno.
- **Combinale in un altro modo quando vuoi.** La nuova scheda Combinato passa dall’uno all’altro dei quattro modi, e Separa ti restituisce le forme. Ciò che hai combinato prima di questa versione resta il tracciato che è.
- **Separa soggetto e sfondo.** Trovi questo comando sulla scheda Riempimento di un’immagine e con un clic destro. L’immagine diventa due livelli: il soggetto scontornato e lo sfondo, completato dove c’era il soggetto. Sposta il soggetto, sfoca lo sfondo o metti del testo tra i due. Ciò che stava dietro al soggetto Bezzle lo inventa dal resto dell’immagine, e tutto avviene sul tuo Mac.

Separa soggetto e sfondo è per ora sul Mac, dove i menu del clic destro mostrano per intero anche le voci più lunghe. Su Windows una forma sottratta dal centro di un’altra ora lascia il suo foro, che prima restava pieno.

## 1.9.6 · 2026-12-01

### en: Large designs open on Windows without holding up Bezzle.

While a big design opens on a PC, Bezzle stays with you. You can go to another tab or close the one that is opening, and an AI assistant connected to Bezzle keeps working.

- **Shared designs open much sooner on Windows.** Bezzle reads everyone’s changes to a shared design in a fraction of the time, so a large one can open in about a third of the time.
- **Closing a design on Windows is quicker.** The picture Explorer shows of it is now drawn in the background, so you can go on sooner.

### de: Große Designs öffnen sich unter Windows, ohne Bezzle aufzuhalten.

Während sich auf einem PC ein großes Design öffnet, bleibt Bezzle für dich da. Du kannst zu einem anderen Tab wechseln oder den Tab schließen, der sich gerade öffnet, und ein mit Bezzle verbundener KI-Assistent arbeitet weiter.

- **Geteilte Designs öffnen sich unter Windows viel früher.** Bezzle liest die Änderungen aller an einem geteilten Design in einem Bruchteil der Zeit. Ein großes ist so in etwa einem Drittel der Zeit offen.
- **Ein Design schließen geht unter Windows schneller.** Das Bild, das der Explorer davon zeigt, entsteht jetzt im Hintergrund. So kannst du früher weitermachen.

### fr: Les grands designs s’ouvrent sous Windows sans retenir Bezzle.

Pendant qu’un grand design s’ouvre sur un PC, Bezzle reste à ta disposition. Tu peux passer à un autre onglet ou fermer celui qui s’ouvre, et un assistant IA connecté à Bezzle continue de travailler.

- **Les designs partagés s’ouvrent bien plus tôt sous Windows.** Bezzle lit les modifications de chacun sur un design partagé en une fraction du temps. Un grand design peut ainsi s’ouvrir en environ un tiers du temps.
- **Fermer un design est plus rapide sous Windows.** L’image que l’Explorateur en montre est maintenant dessinée en arrière-plan, et tu peux continuer plus tôt.

### it: Su Windows i design grandi si aprono senza trattenere Bezzle.

Mentre su un PC si apre un design grande, Bezzle resta a tua disposizione. Puoi passare a un altro pannello o chiudere quello che si sta aprendo, e un assistente IA collegato a Bezzle continua a lavorare.

- **Su Windows i design condivisi si aprono molto prima.** Bezzle legge le modifiche di tutti a un design condiviso in una frazione del tempo. Un design grande può così aprirsi in circa un terzo del tempo.
- **Su Windows chiudere un design è più rapido.** L’immagine che Esplora file ne mostra ora viene disegnata in background, così puoi continuare prima.

## 1.9.5 · 2026-11-24

### en: Resizing with Shift keeps the corners in proportion.

Hold Shift as you resize, and the corners now grow and shrink with the layer, and so do those of everything in it, so a card or a button keeps its look at any size.

- **Designs open sooner on Windows.** Home draws its previews without holding up the design you open, and a design’s pictures are read when they first show, so one full of photos opens in less than half the time.
- **Zooming in close on Windows is quicker.** Bezzle draws only what you can see, so each step far in takes a fraction of the time and much less memory.
- **Closing a design on Windows gives its memory back.** Its pictures go with it.

Also in this update: a design you close without a change keeps its file as it was, on the Mac and on Windows, and Home on the Mac stays quick while it draws the previews of your designs.

### de: Mit der Umschalttaste bleiben die Ecken im Verhältnis.

Hältst du beim Größe ändern die Umschalttaste gedrückt, wachsen und schrumpfen die Ecken jetzt mit der Ebene, und ebenso die von allem, was darin liegt. So behält eine Karte oder ein Button bei jeder Größe sein Aussehen.

- **Designs öffnen sich unter Windows früher.** Die Startseite zeichnet ihre Vorschauen, ohne das Design aufzuhalten, das du öffnest, und die Bilder eines Designs werden erst gelesen, wenn sie zum ersten Mal zu sehen sind. Ein Design voller Fotos öffnet sich so in weniger als der halben Zeit.
- **Nah heranzoomen geht unter Windows schneller.** Bezzle zeichnet nur, was du siehst. Jeder Schritt weit hinein braucht so nur einen Bruchteil der Zeit und viel weniger Speicher.
- **Ein geschlossenes Design gibt unter Windows seinen Speicher frei.** Seine Bilder gehen mit ihm.

Auch in diesem Update: Ein Design, das du ohne Änderung schließt, behält seine Datei, wie sie war, auf dem Mac und unter Windows, und die Startseite auf dem Mac bleibt flüssig, während sie die Vorschauen deiner Designs zeichnet.

### fr: Avec Maj, les angles gardent leurs proportions.

Maintiens Maj pendant que tu redimensionnes, et les angles grandissent et rétrécissent maintenant avec le calque, comme ceux de tout ce qu’il contient. Une carte ou un bouton garde ainsi son allure à toutes les tailles.

- **Les designs s’ouvrent plus tôt sous Windows.** L’accueil dessine ses aperçus sans retenir le design que tu ouvres, et les images d’un design sont lues quand elles apparaissent pour la première fois. Un design plein de photos s’ouvre ainsi en moins de la moitié du temps.
- **Zoomer de près est plus rapide sous Windows.** Bezzle ne dessine que ce que tu vois. Chaque pas très rapproché prend une fraction du temps et beaucoup moins de mémoire.
- **Fermer un design sous Windows libère sa mémoire.** Ses images partent avec lui.

Aussi dans cette mise à jour : un design que tu fermes sans modification garde son fichier tel qu’il était, sur Mac et sous Windows, et l’accueil du Mac reste fluide pendant qu’il dessine les aperçus de tes designs.

### it: Con Maiusc gli angoli restano in proporzione.

Tieni premuto Maiusc mentre ridimensioni, e ora gli angoli crescono e si riducono con il livello, insieme a quelli di tutto ciò che contiene. Così una scheda o un pulsante mantiene il suo aspetto a ogni dimensione.

- **Su Windows i design si aprono prima.** La Home disegna le sue anteprime senza trattenere il design che apri, e le immagini di un design vengono lette quando appaiono per la prima volta. Un design pieno di foto si apre così in meno della metà del tempo.
- **Su Windows lo zoom ravvicinato è più rapido.** Bezzle disegna solo ciò che vedi. Ogni passo molto ravvicinato richiede una frazione del tempo e molta meno memoria.
- **Su Windows chiudere un design libera la sua memoria.** Le sue immagini se ne vanno con lui.

Anche in questo aggiornamento: un design che chiudi senza modifiche mantiene il suo file com’era, su Mac e su Windows, e la Home del Mac resta fluida mentre disegna le anteprime dei tuoi design.

## 1.9.4 · 2026-11-20

### en: Zooming on Windows is quicker.

On a PC, the zoom now keeps up better with your hand. Each step takes about a quarter less time, as Bezzle draws only the design again and leaves the panels as they are. Bezzle also reads the fonts on your PC faster as it starts.

### de: Zoomen unter Windows geht schneller.

Auf einem PC folgt der Zoom deiner Hand jetzt besser. Jeder Schritt braucht etwa ein Viertel weniger Zeit, weil Bezzle nur das Design neu zeichnet und die Seitenleisten lässt, wie sie sind. Auch die Schriften auf deinem PC liest Bezzle beim Start schneller.

### fr: Le zoom est plus rapide sous Windows.

Sur un PC, le zoom suit maintenant mieux ta main. Chaque pas prend environ un quart de temps en moins, car Bezzle ne redessine que le design et laisse les panneaux tels qu’ils sont. Bezzle lit aussi plus vite les polices de ton PC au démarrage.

### it: Lo zoom su Windows è più rapido.

Su un PC lo zoom ora segue meglio la tua mano. Ogni passo richiede circa un quarto di tempo in meno, perché Bezzle ridisegna solo il design e lascia i pannelli come sono. Bezzle legge anche più in fretta i font del tuo PC all’avvio.

## 1.9.3 · 2026-11-16

### en: Designs in Google Drive no longer fill up with copies.

When a design in Google Drive was open on several computers, Google Drive kept its pictures and versions once for each of them, and a design opened from its link could turn up a second time, with a 2 after its name. Neither happens now, on the Mac or on Windows.

- **Every picture once.** Each computer writes into a design only what was made on it, and the rest comes through the folder. Copies Google Drive kept already are taken back in while the design is open.
- **A link opens the design you have.** Opening the link of a design that is already in your designs folder opens it, rather than making a second one.

Also in this update: once every file is exported, Export closes by itself, and stays open only to say what could not be made.

### de: Designs in Google Drive füllen sich nicht mehr mit Kopien.

War ein Design in Google Drive auf mehreren Computern offen, behielt Google Drive seine Bilder und Versionen für jeden davon einmal, und ein Design, das du über seinen Link geöffnet hast, konnte ein zweites Mal auftauchen, mit einer 2 hinter dem Namen. Beides passiert nicht mehr, auf dem Mac und unter Windows.

- **Jedes Bild nur einmal.** Jeder Computer schreibt in ein Design nur, was auf ihm entstanden ist, alles andere kommt über den Ordner. Kopien, die Google Drive schon angelegt hat, holt Bezzle zurück, während das Design offen ist.
- **Ein Link öffnet dein Design.** Öffnest du den Link eines Designs, das schon in deinem Designordner liegt, öffnet sich dieses, statt dass ein zweites entsteht.

Auch in diesem Update: Sind alle Dateien exportiert, schließt sich Exportieren von selbst und bleibt nur offen, um zu sagen, was nicht erstellt werden konnte.

### fr: Les designs dans Google Drive ne se remplissent plus de copies.

Quand un design dans Google Drive était ouvert sur plusieurs ordinateurs, Google Drive gardait ses images et ses versions une fois pour chacun d’eux, et un design ouvert depuis son lien pouvait apparaître une deuxième fois, avec un 2 après son nom. Cela n’arrive plus, ni sur Mac ni sous Windows.

- **Chaque image une seule fois.** Chaque ordinateur n’écrit dans un design que ce qui a été fait sur lui, et le reste arrive par le dossier. Les copies que Google Drive a déjà gardées sont reprises pendant que le design est ouvert.
- **Un lien ouvre ton design.** Ouvrir le lien d’un design qui se trouve déjà dans ton dossier des designs l’ouvre, au lieu d’en créer un second.

Aussi dans cette mise à jour : une fois tous les fichiers exportés, Exporter se ferme tout seul, et ne reste ouvert que pour dire ce qui n’a pas pu être fait.

### it: I design in Google Drive non si riempiono più di copie.

Quando un design in Google Drive era aperto su più computer, Google Drive ne teneva le immagini e le versioni una volta per ciascuno, e un design aperto dal suo link poteva comparire una seconda volta, con un 2 dopo il nome. Ora non succede più, né sul Mac né su Windows.

- **Ogni immagine una volta sola.** Ogni computer scrive in un design solo ciò che è stato fatto su di esso, e il resto arriva tramite la cartella. Le copie che Google Drive ha già tenuto vengono riprese mentre il design è aperto.
- **Un link apre il tuo design.** Aprire il link di un design che è già nella tua cartella dei design lo apre, invece di crearne un secondo.

Anche in questo aggiornamento: quando tutti i file sono esportati, Esporta si chiude da solo, e resta aperto solo per dire cosa non è stato possibile creare.

## 1.9.2 · 2026-11-16

### en: Bezzle's mark greets a design as it opens.

While a design opens, the window no longer stands half empty: Bezzle's mark is pressed into its paper, and the design takes its place as soon as it is ready.

Also in this update: Bezzle for Windows keeps a design in OneDrive, Google Drive or iCloud Drive as one, as the Mac does since 1.9.1. Only the computer you work on saves the design, and a copy the service makes all the same is taken back into it and put in the Recycle Bin.

### de: Das Zeichen von Bezzle begrüßt ein Design, während es sich öffnet.

Während sich ein Design öffnet, steht das Fenster nicht mehr halb leer da: Das Zeichen von Bezzle wird in sein Papier geprägt, und das Design tritt an seine Stelle, sobald es bereit ist.

Auch in diesem Update: Bezzle für Windows hält ein Design in OneDrive, Google Drive oder iCloud Drive beisammen, wie der Mac seit 1.9.1. Nur der Computer, an dem du arbeitest, sichert das Design, und eine Kopie, die der Dienst trotzdem anlegt, holt Bezzle in dein Design zurück und legt sie in den Papierkorb.

### fr: La marque de Bezzle accueille un design pendant qu’il s’ouvre.

Pendant qu’un design s’ouvre, la fenêtre ne reste plus à moitié vide : la marque de Bezzle s’imprime dans son papier, et le design prend sa place dès qu’il est prêt.

Aussi dans cette mise à jour : Bezzle pour Windows garde un design de OneDrive, Google Drive ou iCloud Drive en un seul exemplaire, comme le Mac depuis la 1.9.1. Seul l’ordinateur sur lequel tu travailles enregistre le design, et une copie que le service fait malgré tout est reprise dans ton design puis mise à la corbeille.

### it: Il marchio di Bezzle accoglie un design mentre si apre.

Mentre un design si apre, la finestra non resta più mezza vuota: il marchio di Bezzle si imprime nella sua carta, e il design prende il suo posto appena è pronto.

Anche in questo aggiornamento: Bezzle per Windows tiene un design di OneDrive, Google Drive o iCloud Drive in una sola copia, come il Mac dalla 1.9.1. Solo il computer su cui lavori salva il design, e una copia che il servizio crea comunque viene ripresa nel tuo design e spostata nel Cestino.

## 1.9.1 · 2026-11-15

### en: Designs in iCloud Drive and Google Drive no longer turn up twice.

When a design in a synced folder was open on two Macs, the cloud service often kept a second copy of it, with a 2 after its name. That no longer happens.

Only the Mac you work on saves the design now, and a copy the service makes all the same is taken back into your design and put in the Trash. Bezzle for Windows stays at 1.9.

### de: Designs in iCloud Drive und Google Drive tauchen nicht mehr doppelt auf.

War ein Design in einem synchronisierten Ordner auf zwei Macs offen, legte der Clouddienst oft eine zweite Kopie davon an, mit einer 2 hinter dem Namen. Das passiert nicht mehr.

Nur der Mac, an dem du arbeitest, sichert das Design jetzt, und eine Kopie, die der Dienst trotzdem anlegt, holt Bezzle in dein Design zurück und legt sie in den Papierkorb. Bezzle für Windows bleibt bei 1.9.

### fr: Les designs dans iCloud Drive et Google Drive n’apparaissent plus en double.

Quand un design d’un dossier synchronisé était ouvert sur deux Mac, le service en ligne en gardait souvent une deuxième copie, avec un 2 après son nom. Cela n’arrive plus.

Seul le Mac sur lequel tu travailles enregistre maintenant le design, et une copie que le service fait malgré tout est reprise dans ton design puis mise à la corbeille. Bezzle pour Windows reste à la version 1.9.

### it: I design in iCloud Drive e Google Drive non compaiono più due volte.

Quando un design in una cartella sincronizzata era aperto su due Mac, il servizio cloud ne teneva spesso una seconda copia, con un 2 dopo il nome. Ora non succede più.

Solo il Mac su cui lavori salva il design, e una copia che il servizio crea comunque viene ripresa nel tuo design e spostata nel Cestino. Bezzle per Windows resta alla versione 1.9.

## 1.9 · 2026-11-15

### en: Moving about a large design stays smooth, and Animate copies keys.

Panning and zooming keeps pace with your screen now, even far out in a design with thousands of layers and in Animate. Animate copies keys and turns several layers as one, and 3D goes further.

- **Smooth as you move about.** Pan and pinch as quickly as you like: the canvas keeps up, zoomed far out as well as close in, in Design and in Animate. While you only look around, Bezzle also writes your design to disk far less often.
- **Copy keys.** In Animate, pick keys on the timeline and copy, cut, paste or duplicate them with the usual keys of the Edit menu. Pasted keys land at the playhead, and holding Option as you drag keys drags copies of them.
- **Escape puts it back.** Pressed while you drag a key, a bar, the playhead or the end of the film, Escape puts everything back as it was. Dragged past the top or bottom of the timeline's lines, a selection of keys scrolls them along.
- **Several layers as one body.** In Animate, several picked layers that lie together get one set of handles, to grow, turn and tip them as one. A layer in a group turned in depth stays under the pointer now as you drag it.
- **Shapes keep their keys.** A shape's keyed outlines go with it when you resize it, round its corners and square them again, place a copy of its component at another size, or when someone else resizes it as you work together. From… keeps the other shape's own points and takes a shape turned in depth as you see it.
- **3D closer at hand.** View › Look from the Side shows an artboard from the side, and a group's right-click menu offers Layers Keep Their Depth. The posts under raised layers hide behind nearer ones, a tap in a prototype reaches what is nearest, and an exported SVG keeps layers in the order you see them.
- **Web pages in depth.** A web page you bring in keeps its 3D where Bezzle can show it exactly, such as cards that flip, plates that tilt or a cube of faces. Where it cannot, the import report says why.

Also in this update: Bezzle no longer closes when what a card or a list shows is taken away under it, and a change on a look card in Animate that no key can hold now says on the card that it changed your design. Bezzle for Windows gets what the two share: the order of layers in 3D and in an exported SVG, and the fixes to keyed shapes. The smoother moving about, copying keys, Escape on the timeline, one body on the canvas and Look from the Side are on the Mac for now.

### de: Große Designs bleiben beim Bewegen flüssig, und Animieren kopiert Keyframes.

Verschieben und Zoomen hält jetzt mit deinem Bildschirm Schritt, auch weit herausgezoomt in einem Design mit Tausenden von Ebenen und in Animieren. Animieren kopiert Keyframes und dreht mehrere Ebenen wie eine, und 3D geht weiter.

- **Flüssig beim Bewegen.** Verschieb und zoom so schnell du willst: Die Arbeitsfläche kommt mit, weit draußen wie ganz nah, in Design wie in Animieren. Solange du dich nur umsiehst, schreibt Bezzle dein Design außerdem viel seltener auf die Festplatte.
- **Keyframes kopieren.** Wähle in Animieren Keyframes auf der Zeitleiste und kopiere, schneide aus, setze ein oder dupliziere sie mit den gewohnten Tasten des Menüs Bearbeiten. Eingesetzte Keyframes landen an der Abspielposition, und hältst du beim Ziehen die Wahltaste, ziehst du Kopien davon.
- **Esc stellt alles zurück.** Drückst du Esc, während du einen Keyframe, einen Balken, die Abspielposition oder das Ende des Films ziehst, ist alles wieder wie vorher. Ziehst du eine Auswahl von Keyframes über den oberen oder unteren Rand der Zeilen hinaus, rollen sie mit.
- **Mehrere Ebenen als ein Körper.** In Animieren bekommen mehrere gewählte Ebenen, die beieinanderliegen, gemeinsame Griffe, mit denen du sie wie eine vergrößerst, drehst und kippst. Eine Ebene in einer in die Tiefe gedrehten Gruppe bleibt jetzt beim Ziehen unter dem Zeiger.
- **Formen behalten ihre Keyframes.** Die Keyframes einer Kontur gehen mit, wenn du die Form vergrößerst, ihre Ecken rundest und wieder eckig machst, eine Kopie ihrer Komponente in anderer Größe einsetzt oder wenn jemand anderes sie beim gemeinsamen Arbeiten vergrößert. Von … behält die Punkte der anderen Form und übernimmt eine in die Tiefe gedrehte Form so, wie du sie siehst.
- **3D näher zur Hand.** Darstellung › Von der Seite schauen zeigt eine Zeichenfläche von der Seite, und das Kontextmenü einer Gruppe bietet Ebenen behalten ihre Tiefe an. Die Stützen unter angehobenen Ebenen verschwinden hinter näheren, ein Tippen im Prototyp trifft, was am nächsten ist, und ein exportiertes SVG behält die Reihenfolge, die du siehst.
- **Webseiten in der Tiefe.** Eine Webseite, die du hereinholst, behält ihr 3D, wo Bezzle es genau zeigen kann, etwa Karten, die sich wenden, Platten, die kippen, oder einen Würfel aus Flächen. Wo nicht, sagt der Importbericht, warum.

Auch in diesem Update: Bezzle wird nicht mehr beendet, wenn unter einer Karte oder Liste weggenommen wird, was sie zeigt, und eine Änderung auf einer Karte für das Aussehen in Animieren, die kein Keyframe halten kann, sagt jetzt auf der Karte, dass sie dein Design geändert hat. Bezzle für Windows bekommt, was beide teilen: die Reihenfolge der Ebenen in 3D und in einem exportierten SVG und die Korrekturen an Formen mit Keyframes. Das flüssigere Bewegen, das Kopieren von Keyframes, Esc auf der Zeitleiste, ein Körper auf der Arbeitsfläche und Von der Seite schauen gibt es vorerst auf dem Mac.

### fr: Un grand design reste fluide quand tu te déplaces, et Animer copie les images clés.

Se déplacer et zoomer suit maintenant ton écran, même de très loin dans un design de milliers de calques et dans Animer. Animer copie les images clés et fait tourner plusieurs calques comme un seul, et la 3D va plus loin.

- **Fluide quand tu te déplaces.** Déplace-toi et zoome aussi vite que tu veux : la zone de travail suit, de très loin comme de tout près, dans Design comme dans Animer. Tant que tu ne fais que regarder, Bezzle enregistre aussi ton design bien moins souvent sur le disque.
- **Copier les images clés.** Dans Animer, choisis des images clés dans la timeline et copie, coupe, colle ou duplique-les avec les raccourcis habituels. Les images clés collées arrivent à la tête de lecture, et en tenant Option pendant que tu fais glisser des images clés, tu en fais glisser des copies.
- **Échap remet tout en place.** Pressée pendant que tu fais glisser une image clé, une barre, la tête de lecture ou la fin du film, la touche Échap remet tout comme avant. Une sélection d’images clés tirée au-delà du haut ou du bas des lignes de la timeline les fait défiler.
- **Plusieurs calques comme un seul corps.** Dans Animer, plusieurs calques choisis qui se touchent reçoivent des poignées communes, pour les agrandir, les tourner et les basculer comme un seul. Un calque dans un groupe tourné en profondeur reste maintenant sous le pointeur quand tu le fais glisser.
- **Les formes gardent leurs images clés.** Les images clés d’un contour suivent la forme quand tu l’agrandis, arrondis ses angles puis les rends droits, places une copie de son composant à une autre taille, ou quand quelqu’un d’autre l’agrandit pendant que vous travaillez ensemble. De… garde les points de l’autre forme et prend une forme tournée en profondeur comme tu la vois.
- **La 3D plus à portée de main.** Présentation › Regarder de côté montre un plan de travail de côté, et le menu contextuel d’un groupe propose Les calques gardent leur profondeur. Les tiges sous les calques soulevés se cachent derrière les plus proches, un toucher dans un prototype atteint ce qui est le plus près, et un SVG exporté garde les calques dans l’ordre où tu les vois.
- **Des pages web en profondeur.** Une page web que tu importes garde sa 3D là où Bezzle peut la montrer exactement, comme des cartes qui se retournent, des plaques qui basculent ou un cube de faces. Là où il ne le peut pas, le rapport d’importation dit pourquoi.

Aussi dans cette mise à jour : Bezzle ne se ferme plus quand ce que montre une carte ou une liste lui est retiré, et un changement sur une carte d’apparence dans Animer qu’aucune image clé ne peut retenir dit maintenant sur la carte qu’il a modifié ton design. Bezzle pour Windows reçoit ce que les deux partagent : l’ordre des calques en 3D et dans un SVG exporté, et les corrections des formes à images clés. Les déplacements plus fluides, la copie des images clés, Échap dans la timeline, un seul corps sur la zone de travail et Regarder de côté sont pour l’instant sur Mac.

### it: Un design grande resta fluido mentre ti muovi, e Anima copia i fotogrammi chiave.

Spostarsi e zoomare ora tiene il passo del tuo schermo, anche da lontano in un design con migliaia di livelli e in Anima. Anima copia i fotogrammi chiave e gira più livelli come uno solo, e il 3D va più lontano.

- **Fluido mentre ti muovi.** Spostati e zooma veloce quanto vuoi: l’area di lavoro ti segue, da lontano come da vicino, in Design come in Anima. Mentre ti guardi soltanto intorno, Bezzle scrive anche il tuo design sul disco molto meno spesso.
- **Copia i fotogrammi chiave.** In Anima, scegli dei fotogrammi chiave nella timeline e copiali, tagliali, incollali o duplicali con le solite scorciatoie. I fotogrammi chiave incollati arrivano alla testina di riproduzione, e se tieni premuto Opzione mentre li trascini, ne trascini delle copie.
- **Esc rimette tutto a posto.** Premuto mentre trascini un fotogramma chiave, una barra, la testina di riproduzione o la fine del film, Esc rimette tutto com’era. Una selezione di fotogrammi chiave trascinata oltre il bordo alto o basso delle righe della timeline le fa scorrere.
- **Più livelli come un solo corpo.** In Anima, più livelli scelti che stanno insieme ricevono maniglie comuni, per ingrandirli, girarli e inclinarli come uno solo. Un livello in un gruppo girato in profondità ora resta sotto il puntatore mentre lo trascini.
- **Le forme tengono i loro fotogrammi chiave.** I fotogrammi chiave di un contorno seguono la forma quando la ingrandisci, ne arrotondi gli angoli e poi li rendi di nuovo vivi, metti una copia del suo componente in un’altra dimensione, o quando qualcun altro la ingrandisce mentre lavorate insieme. Da… tiene i punti dell’altra forma e prende una forma girata in profondità come la vedi.
- **Il 3D più a portata di mano.** Vista › Guarda di lato mostra una tavola da disegno di lato, e il menu contestuale di un gruppo offre I livelli mantengono la profondità. Gli steli sotto i livelli sollevati si nascondono dietro quelli più vicini, un tocco in un prototipo raggiunge ciò che è più vicino, e un SVG esportato tiene i livelli nell’ordine in cui li vedi.
- **Pagine web in profondità.** Una pagina web che importi mantiene il suo 3D dove Bezzle può mostrarlo esattamente, come schede che si girano, piani che si inclinano o un cubo di facce. Dove non può, il resoconto dell’importazione dice perché.

Anche in questo aggiornamento: Bezzle non si chiude più quando ciò che mostra una scheda o un elenco gli viene tolto, e una modifica su una scheda dell’aspetto in Anima che nessun fotogramma chiave può contenere ora dice sulla scheda che ha cambiato il tuo design. Bezzle per Windows riceve ciò che i due condividono: l’ordine dei livelli in 3D e in un SVG esportato, e le correzioni alle forme con fotogrammi chiave. Lo spostamento più fluido, la copia dei fotogrammi chiave, Esc nella timeline, un solo corpo sull’area di lavoro e Guarda di lato sono per ora sul Mac.

## 1.8.1 · 2026-11-14

### en: Picking the camera in Animate no longer closes Bezzle.

In Bezzle 1.8 on the Mac, picking the camera in Animate while a layer's Fill, Border or Shadow card was showing closed the app. That is fixed. Bezzle for Windows did not have this fault and stays at 1.8.

### de: Die Kamera in Animieren zu wählen beendet Bezzle nicht mehr.

In Bezzle 1.8 auf dem Mac wurde die App beendet, wenn du in Animieren die Kamera gewählt hast, während die Karte Füllung, Rahmen oder Schatten einer Ebene zu sehen war. Das ist behoben. Bezzle für Windows hatte diesen Fehler nicht und bleibt bei 1.8.

### fr: Choisir la caméra dans Animer ne ferme plus Bezzle.

Dans Bezzle 1.8 sur Mac, choisir la caméra dans Animer alors que la carte Remplissage, Bordure ou Ombre d’un calque était affichée fermait l’app. C’est corrigé. Bezzle pour Windows n’avait pas ce défaut et reste à la version 1.8.

### it: Scegliere la camera in Anima non chiude più Bezzle.

In Bezzle 1.8 sul Mac, scegliere la camera in Anima mentre era visibile la scheda Riempimento, Bordo o Ombra di un livello chiudeva l’app. Ora è risolto. Bezzle per Windows non aveva questo difetto e resta alla versione 1.8.

## 1.8 · 2026-11-14

### en: Animate goes much further.

Colours, corners and shadows change over time now, one shape turns into another, and the camera can focus near or far. The timeline, movies, 3D scenes and Vectorize have grown with it.

- **Looks that change over time.** In Animate, put the playhead where you like and change a layer's colour, gradient, border, corners or shadow, with the same cards as in your design. It becomes a key, and the look glides from one key to the next. Your design keeps its own look.
- **One shape into another.** With Edit Points in Animate, a click on the outline adds a point and Delete takes one away, at that moment only. From… gives a shape the outline of another, so a star becomes a circle.
- **A camera that focuses.** The Camera has Focus and Blur now. Where layers stand at different depths, what is nearer or further than the focus turns softly blurred, as you work and in a saved movie. Pick layers and choose Focus the Camera Here, and the camera is sharp on them from that moment on.
- **A timeline you can get close to.** Pinch to look closer and move along with two fingers. Drag across the empty part of the timeline to pick many keys at once. Choose Spring as a pace and drag sideways to set its bounce.
- **Movies without bands.** Gentle gradients, soft shadows and slow fades stay smooth in a saved movie. Save as Movie also offers HEVC 10 bit beside H.264, for the smoothest tones.
- **More in 3D.** Several layers picked together turn in depth as one body. Hold Control and drag beside the layers to look at an artboard from the side (Alt on Windows). A group can let its layers keep their depth, so each one stands in the scene on its own.
- **Vectorize finds gradients.** Colours that run in a picture become real gradient fills. Thin lines come out evenly thick, and small text keeps more of its detail.
- **More of a website stays live.** A WebGL background that glows, blurs or leaves trails now comes in as a live fill on the Mac, where it used to become a picture.

Also in this update: the welcome tour has lessons on Vectorize and Animate, and Remove Background on Windows needs less memory. A design shared by link plays its film in the browser, speaks your language and shows who else is looking. Bezzle for Windows also turns one shape into another and has the closer timeline, the spring's bounce, everything new in 3D and the better Vectorize. Looks that change over time, the camera's focus, picking many keys at once and the smoother movies are on the Mac for now.

### de: Animieren kann jetzt viel mehr.

Farben, Ecken und Schatten verändern sich jetzt mit der Zeit, eine Form wird zu einer anderen, und die Kamera kann nah oder fern scharf stellen. Die Zeitleiste, Videos, 3D-Szenen und Vektorisieren sind mitgewachsen.

- **Aussehen, das sich mit der Zeit ändert.** Setz in Animieren die Abspielposition, wohin du willst, und ändere Farbe, Verlauf, Rahmen, Ecken oder Schatten einer Ebene, mit denselben Karten wie in deinem Design. Daraus wird ein Keyframe, und das Aussehen gleitet von einem Keyframe zum nächsten. Dein Design behält sein eigenes Aussehen.
- **Eine Form wird zur anderen.** Mit Punkte bearbeiten in Animieren fügt ein Klick auf die Kontur einen Punkt hinzu, und die Löschtaste nimmt einen weg, nur in diesem Moment. Von … gibt einer Form die Kontur einer anderen, und aus einem Stern wird ein Kreis.
- **Eine Kamera, die scharf stellt.** Die Kamera hat jetzt Fokus und Unschärfe. Wo Ebenen unterschiedlich tief stehen, wird weich unscharf, was näher oder weiter weg ist als der Fokus, beim Arbeiten und im gesicherten Video. Wähle Ebenen und dann Kamera hier scharf stellen, und die Kamera stellt ab diesem Moment auf sie scharf.
- **Eine Zeitleiste, an die du nah herankommst.** Zieh zwei Finger auseinander, um näher hinzusehen, und schieb mit zwei Fingern weiter. Zieh über den leeren Teil der Zeitleiste, um viele Keyframes auf einmal zu wählen. Wähle Feder als Tempo und zieh seitwärts, um ihr Nachfedern einzustellen.
- **Videos ohne Streifen.** Sanfte Verläufe, weiche Schatten und langsames Einblenden bleiben in einem gesicherten Video glatt. Als Video sichern bietet neben H.264 auch HEVC 10 Bit an, für die glattesten Töne.
- **Mehr in 3D.** Mehrere gewählte Ebenen drehen sich in der Tiefe wie ein Körper. Halte ctrl gedrückt und zieh neben den Ebenen, um eine Zeichenfläche von der Seite zu sehen (unter Windows Alt). Eine Gruppe kann ihren Ebenen die Tiefe lassen, dann steht jede für sich in der Szene.
- **Vektorisieren findet Verläufe.** Farben, die in einem Bild ineinanderlaufen, werden zu echten Verläufen. Dünne Linien kommen gleichmäßig dick heraus, und kleine Schrift behält mehr von ihren Details.
- **Mehr von einer Website bleibt lebendig.** Ein WebGL-Hintergrund, der leuchtet, weichzeichnet oder Spuren zieht, kommt auf dem Mac jetzt als lebendige Füllung an, wo er bisher ein Bild wurde.

Auch in diesem Update: Der Willkommensrundgang hat Lektionen zu Vektorisieren und Animieren, und Hintergrund entfernen braucht unter Windows weniger Speicher. Ein per Link geteiltes Design spielt seinen Film im Browser, spricht deine Sprache und zeigt, wer sonst noch zuschaut. Bezzle für Windows verwandelt Formen ebenfalls und hat die Zeitleiste aus der Nähe, das Nachfedern, alles Neue in 3D und das bessere Vektorisieren. Aussehen, das sich mit der Zeit ändert, den Fokus der Kamera, das Wählen vieler Keyframes auf einmal und die glatteren Videos gibt es vorerst auf dem Mac.

### fr: Animer va beaucoup plus loin.

Les couleurs, les angles et les ombres changent maintenant avec le temps, une forme en devient une autre, et la caméra peut faire la mise au point de près ou de loin. La timeline, les vidéos, les scènes en 3D et Vectoriser ont grandi avec.

- **Une apparence qui change avec le temps.** Dans Animer, place la tête de lecture où tu veux et change la couleur, le dégradé, la bordure, les angles ou l’ombre d’un calque, avec les mêmes cartes que dans ton design. Cela devient une image clé, et l’apparence glisse d’une image clé à la suivante. Ton design garde la sienne.
- **Une forme en devient une autre.** Avec Modifier les points dans Animer, un clic sur le contour ajoute un point et la touche Supprimer en retire un, à ce moment seulement. De… donne à une forme le contour d’une autre, et une étoile devient un cercle.
- **Une caméra qui fait la mise au point.** La Caméra a maintenant Mise au point et Flou. Là où les calques se tiennent à des profondeurs différentes, ce qui est plus près ou plus loin que la mise au point devient doucement flou, pendant que tu travailles comme dans une vidéo enregistrée. Choisis des calques puis Faire la mise au point ici, et la caméra est nette sur eux à partir de ce moment.
- **Une timeline que tu peux voir de près.** Écarte deux doigts pour regarder de plus près et avance avec deux doigts. Fais glisser sur la partie vide de la timeline pour choisir beaucoup d’images clés d’un coup. Choisis Ressort comme allure et fais glisser sur le côté pour régler son rebond.
- **Des vidéos sans bandes.** Les dégradés doux, les ombres diffuses et les fondus lents restent lisses dans une vidéo enregistrée. Enregistrer en vidéo propose aussi HEVC 10 bits à côté de H.264, pour les tons les plus lisses.
- **Plus de 3D.** Plusieurs calques choisis ensemble tournent en profondeur comme un seul corps. Maintiens Contrôle et fais glisser à côté des calques pour regarder un plan de travail de côté (Alt sous Windows). Un groupe peut laisser leur profondeur à ses calques, et chacun se tient alors seul dans la scène.
- **Vectoriser trouve les dégradés.** Les couleurs qui se fondent dans une image deviennent de vrais dégradés. Les lignes fines ressortent d’une épaisseur régulière, et les petits textes gardent plus de détails.
- **Un site web reste plus vivant.** Un fond WebGL qui brille, floute ou laisse des traînées arrive maintenant sur Mac comme un remplissage vivant, là où il devenait une image.

Aussi dans cette mise à jour : la visite de bienvenue a des leçons sur Vectoriser et Animer, et Supprimer l’arrière-plan demande moins de mémoire sous Windows. Un design partagé par lien joue son film dans le navigateur, parle ta langue et montre qui d’autre regarde. Bezzle pour Windows transforme lui aussi une forme en une autre et a la timeline vue de près, le rebond du ressort, toutes les nouveautés en 3D et un meilleur Vectoriser. L’apparence qui change avec le temps, la mise au point de la caméra, le choix de beaucoup d’images clés d’un coup et les vidéos plus lisses sont sur le Mac pour l’instant.

### it: Anima va molto più lontano.

Colori, angoli e ombre ora cambiano nel tempo, una forma diventa un’altra, e la camera può mettere a fuoco vicino o lontano. La timeline, i video, le scene 3D e Vettorizza sono cresciuti insieme.

- **Un aspetto che cambia nel tempo.** In Anima, porta la testina di riproduzione dove vuoi e cambia il colore, la sfumatura, il bordo, gli angoli o l’ombra di un livello, con le stesse schede del tuo design. Diventa un fotogramma chiave, e l’aspetto scivola da un fotogramma chiave al successivo. Il tuo design tiene il suo.
- **Una forma diventa un’altra.** Con Modifica punti in Anima, un clic sul contorno aggiunge un punto e il tasto Elimina ne toglie uno, solo in quel momento. Da… dà a una forma il contorno di un’altra, e una stella diventa un cerchio.
- **Una camera che mette a fuoco.** La Camera ora ha Messa a fuoco e Sfocatura. Dove i livelli stanno a profondità diverse, ciò che è più vicino o più lontano del fuoco diventa dolcemente sfocato, mentre lavori e in un video salvato. Scegli dei livelli e poi Metti a fuoco qui, e la camera li mette a fuoco da quel momento in poi.
- **Una timeline da guardare da vicino.** Allarga due dita per guardare più da vicino e scorri con due dita. Trascina sulla parte vuota della timeline per scegliere molti fotogrammi chiave insieme. Scegli Molla come andamento e trascina di lato per regolarne il rimbalzo.
- **Video senza bande.** Le sfumature delicate, le ombre morbide e le dissolvenze lente restano uniformi in un video salvato. Salva come video offre anche HEVC 10 bit accanto a H.264, per i toni più uniformi.
- **Più 3D.** Più livelli scelti insieme ruotano in profondità come un corpo solo. Tieni premuto Controllo e trascina accanto ai livelli per guardare una tavola da disegno di lato (Alt su Windows). Un gruppo può lasciare ai suoi livelli la loro profondità, e ognuno sta nella scena per conto suo.
- **Vettorizza trova le sfumature.** I colori che sfumano in un’immagine diventano vere sfumature. Le linee sottili escono di spessore uniforme, e il testo piccolo conserva più dettagli.
- **Un sito web resta più vivo.** Uno sfondo WebGL che brilla, sfoca o lascia scie ora arriva sul Mac come un riempimento vivo, dove prima diventava un’immagine.

Anche in questo aggiornamento: il tour di benvenuto ha lezioni su Vettorizza e Anima, e Rimuovi sfondo richiede meno memoria su Windows. Un design condiviso con un link riproduce il suo film nel browser, parla la tua lingua e mostra chi altro sta guardando. Anche Bezzle per Windows trasforma una forma in un’altra e ha la timeline da vicino, il rimbalzo della molla, tutte le novità in 3D e un Vettorizza migliore. L’aspetto che cambia nel tempo, la messa a fuoco della camera, la scelta di molti fotogrammi chiave insieme e i video più uniformi per ora sono sul Mac.

## 1.7 · 2026-11-14

### en: Your designs can move now.

Animate is a fourth way of seeing a design, beside Design, Prototype and Inspect. Layers come on, move, turn and fade over time, a camera flies over the artboard in 2D and 3D, and the film is saved as a movie.

- **Pose it, and it is a key.** Pick a layer, put the playhead where you like, and move, grow, turn or fade the layer right on the canvas. Your design stays as it is: Animate keeps only how it changes over time.
- **Moves in one click.** Moves gives what is picked a ready-made way to come on or go: Fade, Rise, Drop, Slide, Pop, Zoom, Flip, Focus or Draw, for several layers one after another if you like.
- **A camera over your design.** Pick the Camera to come closer, roll, tip the scene back or swing round it. Layers raised above the page show how high they stand as the camera moves.
- **Lines and shapes that change.** With Draw, a line draws itself on. Edit Points moves a shape's points at the playhead, so one outline turns into another.
- **Save as Movie.** The film is saved as a movie, as sharp as your design however close the camera comes.
- **Every artboard is a 3D scene.** Hold Control while you move a layer (Alt on Windows) to bring it nearer or push it away. Everything on an artboard is seen from one point, and what is nearer covers what is further.
- **Websites into your design.** Import from a Website opens Bezzle's own browser. Sign in, go where you like, and bring pages in as they are shown, several at once. A page's moving WebGL background comes along as a live fill, which you can animate too.

Bezzle for Windows has all of this as well, and now Vectorize too.

### de: Deine Designs kommen in Bewegung.

Animieren ist eine vierte Art, ein Design zu sehen, neben Design, Prototyp und Untersuchen. Ebenen erscheinen, bewegen sich, drehen sich und blenden aus, eine Kamera fliegt in 2D und 3D über die Zeichenfläche, und der Film lässt sich als Video sichern.

- **Was du hinstellst, wird ein Keyframe.** Wähle eine Ebene, setze die Abspielposition, wohin du willst, und verschiebe, vergrößere, drehe oder blende die Ebene direkt auf der Arbeitsfläche. Dein Design bleibt, wie es ist: Animieren merkt sich nur, wie es sich mit der Zeit verändert.
- **Bewegungen mit einem Klick.** Unter Bewegungen bekommt, was du gewählt hast, eine fertige Art zu erscheinen oder zu gehen: Einblenden, Aufsteigen, Fallen, Schieben, Pop, Zoom, Klappen, Fokus oder Zeichnen, für mehrere Ebenen auch nacheinander.
- **Eine Kamera über deinem Design.** Wähle die Kamera, um näher zu kommen, zu rollen, die Szene nach hinten zu neigen oder um sie herum zu schwenken. Ebenen, die über der Seite schweben, zeigen dabei, wie hoch sie stehen.
- **Linien und Formen, die sich verändern.** Mit Zeichnen zeichnet sich eine Linie von selbst. Mit Punkte bearbeiten verschiebst du die Punkte einer Form an der Abspielposition, und eine Kontur wird zu einer anderen.
- **Als Video sichern.** Der Film wird als Video gesichert, so scharf wie dein Design, wie nah die Kamera auch kommt.
- **Jede Zeichenfläche ist eine 3D-Szene.** Halte ctrl gedrückt, während du eine Ebene bewegst (unter Windows Alt), um sie näher zu holen oder wegzuschieben. Alles auf einer Zeichenfläche wird von einem Punkt aus gesehen, und was näher ist, deckt ab, was weiter weg liegt.
- **Websites in dein Design.** Von einer Website importieren öffnet Bezzles eigenen Browser. Melde dich an, geh, wohin du willst, und übernimm Seiten so, wie sie gezeigt werden, auch mehrere auf einmal. Ein bewegter WebGL-Hintergrund kommt als lebendige Füllung mit, die du ebenfalls animieren kannst.

Bezzle für Windows kann all das auch, und jetzt auch Vektorisieren.

### fr: Tes designs bougent maintenant.

Animer est une quatrième façon de voir un design, à côté de Design, Prototype et Inspecter. Les calques apparaissent, se déplacent, tournent et s’effacent avec le temps, une caméra survole le plan de travail en 2D et en 3D, et le film s’enregistre en vidéo.

- **Ce que tu poses devient une image clé.** Choisis un calque, place la tête de lecture où tu veux, puis déplace, agrandis, tourne ou estompe le calque directement sur la zone de travail. Ton design reste tel qu’il est : Animer garde seulement la façon dont il change avec le temps.
- **Des mouvements en un clic.** Mouvements donne à ce que tu as choisi une façon toute prête d’arriver ou de partir : Fondu, Montée, Chute, Glisser, Pop, Zoom, Bascule, Netteté ou Dessin, pour plusieurs calques l’un après l’autre si tu veux.
- **Une caméra au-dessus de ton design.** Choisis la Caméra pour t’approcher, faire un roulis, incliner la scène vers l’arrière ou pivoter autour. Les calques soulevés au-dessus de la page montrent leur hauteur quand la caméra bouge.
- **Des lignes et des formes qui changent.** Avec Dessin, une ligne se trace d’elle-même. Modifier les points déplace les points d’une forme à la tête de lecture, et un contour devient un autre.
- **Enregistrer en vidéo.** Le film s’enregistre en vidéo, aussi net que ton design, si près que vienne la caméra.
- **Chaque plan de travail est une scène en 3D.** Maintiens Contrôle pendant que tu déplaces un calque (Alt sous Windows) pour le rapprocher ou l’éloigner. Tout ce qui est sur un plan de travail est vu d’un seul point, et ce qui est plus près cache ce qui est plus loin.
- **Des sites web dans ton design.** Importer depuis un site web ouvre le navigateur de Bezzle. Connecte-toi, va où tu veux et importe les pages telles qu’elles s’affichent, plusieurs à la fois. Un fond WebGL animé arrive comme un remplissage vivant, que tu peux animer aussi.

Bezzle pour Windows fait tout cela aussi, et maintenant Vectoriser.

### it: I tuoi design ora si muovono.

Anima è un quarto modo di vedere un design, accanto a Design, Prototipo e Ispeziona. I livelli entrano, si spostano, ruotano e svaniscono nel tempo, una camera vola sulla tavola da disegno in 2D e in 3D, e il film si salva come video.

- **Ciò che metti in posa diventa un fotogramma chiave.** Scegli un livello, porta la testina di riproduzione dove vuoi e sposta, ingrandisci, ruota o sfuma il livello direttamente nell’area di lavoro. Il tuo design resta com’è: Anima tiene solo il modo in cui cambia nel tempo.
- **Movimenti con un clic.** Movimenti dà a ciò che hai scelto un modo già pronto di entrare o uscire: Dissolvenza, Salita, Caduta, Scorri, Pop, Zoom, Ribalta, Fuoco o Disegno, anche per più livelli uno dopo l’altro.
- **Una camera sopra il tuo design.** Scegli la Camera per avvicinarti, ruotare, inclinare la scena all’indietro o girarle intorno. I livelli sollevati sopra la pagina mostrano quanto sono alti mentre la camera si muove.
- **Linee e forme che cambiano.** Con Disegno una linea si traccia da sola. Modifica punti sposta i punti di una forma alla testina di riproduzione, e un contorno diventa un altro.
- **Salva come video.** Il film si salva come video, nitido come il tuo design, per quanto vicino arrivi la camera.
- **Ogni tavola da disegno è una scena 3D.** Tieni premuto Controllo mentre sposti un livello (Alt su Windows) per avvicinarlo o allontanarlo. Tutto su una tavola da disegno è visto da un solo punto, e ciò che è più vicino copre ciò che è più lontano.
- **Siti web nel tuo design.** Importa da un sito web apre il browser di Bezzle. Accedi, vai dove vuoi e porta dentro le pagine come vengono mostrate, anche più di una alla volta. Uno sfondo WebGL animato arriva come un riempimento vivo, che puoi anche animare.

Bezzle per Windows fa tutto questo, e ora anche Vettorizza.

## 1.6.1 · 2026-11-10

### en: Remove Background asks far less of your computer.

Taking the background away from a photo no longer needs a large computer. Bezzle now finds the subject in a way your Mac or PC can afford, and shows you the work as it goes.

- **Far less memory.** Before, Remove Background could make Bezzle quit or slow the whole computer on a Mac or PC with little memory. Now it needs far less, and on a smaller computer Bezzle takes a lighter way, with edges nearly as fine.
- **Faster on Windows.** A cutout that took more than a minute on a PC without a strong graphics card is now done in a fraction of the time.
- **You see how far it is.** Subject alone fills while Bezzle works. A pencil line rests loosely round the photo, closes in on the subject at the end, and only then does the background fall away.
- **Change your mind.** Choose Whole picture while it is still working, and the photo stays as it was.

The first cutout after an update takes a few seconds longer, while Bezzle gets ready for your computer.

### de: Hintergrund entfernen verlangt deinem Computer viel weniger ab.

Um den Hintergrund eines Fotos zu entfernen, braucht es keinen großen Computer mehr. Bezzle findet das Motiv jetzt auf einem Weg, den dein Mac oder PC gut schafft, und zeigt dir die Arbeit, während sie läuft.

- **Viel weniger Speicher.** Bisher konnte Hintergrund entfernen auf einem Mac oder PC mit wenig Speicher Bezzle beenden oder den ganzen Computer ausbremsen. Jetzt braucht es viel weniger, und auf kleineren Computern nimmt Bezzle einen leichteren Weg, mit fast ebenso feinen Kanten.
- **Schneller auf Windows.** Ein Ausschnitt, der auf einem PC ohne starke Grafikkarte über eine Minute dauerte, ist jetzt in einem Bruchteil der Zeit fertig.
- **Du siehst, wie weit es ist.** Nur Motiv füllt sich, während Bezzle arbeitet. Eine Bleistiftlinie liegt locker um das Foto, zieht sich am Ende um das Motiv zusammen, und erst dann fällt der Hintergrund weg.
- **Anders überlegt.** Wähle Ganzes Bild, solange Bezzle noch arbeitet, und das Foto bleibt, wie es war.

Der erste Ausschnitt nach einem Update dauert ein paar Sekunden länger, weil Bezzle sich auf deinen Computer einstellt.

### fr: Supprimer l’arrière-plan demande bien moins à ton ordinateur.

Détourer une photo ne demande plus un gros ordinateur. Bezzle trouve maintenant le sujet d’une façon que ton Mac ou ton PC supporte bien, et te montre le travail pendant qu’il avance.

- **Bien moins de mémoire.** Jusqu’ici, Supprimer l’arrière-plan pouvait faire quitter Bezzle ou ralentir tout l’ordinateur sur un Mac ou un PC avec peu de mémoire. Il lui en faut maintenant bien moins, et sur un petit ordinateur Bezzle prend un chemin plus léger, avec des contours presque aussi fins.
- **Plus rapide sur Windows.** Un détourage qui prenait plus d’une minute sur un PC sans carte graphique puissante est maintenant fait en une fraction du temps.
- **Tu vois où il en est.** Sujet seul se remplit pendant que Bezzle travaille. Un trait de crayon repose autour de la photo, se resserre sur le sujet à la fin, et c’est seulement alors que l’arrière-plan tombe.
- **Tu changes d’avis.** Choisis Image entière pendant que Bezzle travaille encore, et la photo reste comme elle était.

Le premier détourage après une mise à jour prend quelques secondes de plus, le temps que Bezzle se prépare pour ton ordinateur.

### it: Rimuovi sfondo chiede molto meno al tuo computer.

Per togliere lo sfondo a una foto non serve più un computer potente. Bezzle ora trova il soggetto in un modo che il tuo Mac o PC regge bene, e ti mostra il lavoro mentre procede.

- **Molta meno memoria.** Finora Rimuovi sfondo poteva far chiudere Bezzle o rallentare tutto il computer su un Mac o un PC con poca memoria. Ora gliene serve molta meno, e su un computer più piccolo Bezzle prende una strada più leggera, con contorni quasi altrettanto fini.
- **Più veloce su Windows.** Un ritaglio che su un PC senza una scheda grafica potente richiedeva più di un minuto ora è pronto in una frazione del tempo.
- **Vedi a che punto è.** Solo soggetto si riempie mentre Bezzle lavora. Una linea a matita sta attorno alla foto, si stringe sul soggetto alla fine, e solo allora lo sfondo cade.
- **Ci ripensi.** Scegli Immagine intera mentre Bezzle sta ancora lavorando, e la foto resta com’era.

Il primo ritaglio dopo un aggiornamento richiede qualche secondo in più, mentre Bezzle si prepara per il tuo computer.

## 1.6 · 2026-11-10

### en: Turn a picture into shapes.

Vectorize makes a picture into shapes you can edit: a logo, an illustration, a drawing. Pick the picture, choose Vectorize, and it lies in your design as layers with straight lines, sharp corners and smooth curves.

- **Shapes where the picture was.** The picture becomes a group in the same place and at the same size: rectangles and ellipses where it drew some, paths for everything else, each in its colour. Change a colour, move a point, scale it as large as you like.
- **Made for the pictures you really have.** A logo saved as a JPEG, a small or blurry picture: straight edges come out as single lines, thin lines stay whole, and what the compression left along the edges stays out.
- **Detail decides how much you get.** On the Vector card, Detail goes from a few bold shapes to every small thing in the picture. Beside it you set how many colours there are and how closely the outlines follow, and you see the result while you drag.

Vectorize is on the Mac for now. Bezzle for Windows opens and edits what it made like any other design.

### de: Aus einem Bild werden Formen.

Vektorisieren macht aus einem Bild Formen, die du bearbeiten kannst: ein Logo, eine Illustration, eine Zeichnung. Wähle das Bild, wähle Vektorisieren, und es liegt als Ebenen in deinem Design, mit geraden Linien, scharfen Ecken und glatten Kurven.

- **Formen, wo das Bild war.** Das Bild wird zu einer Gruppe am selben Ort und in derselben Größe: Rechtecke und Ellipsen, wo es welche zeigt, Pfade für alles andere, jede Form in ihrer Farbe. Ändere eine Farbe, verschiebe einen Punkt, vergrößere es, so weit du willst.
- **Für die Bilder, die du wirklich hast.** Ein Logo als JPEG, ein kleines oder unscharfes Bild: Gerade Kanten werden zu einzelnen Linien, dünne Linien bleiben ganz, und was die Komprimierung an den Kanten hinterlassen hat, bleibt draußen.
- **Details bestimmt, wie viel du bekommst.** Auf der Karte Vektor reicht Details von wenigen klaren Formen bis zu jeder Kleinigkeit im Bild. Daneben legst du fest, wie viele Farben es gibt und wie eng die Konturen folgen, und du siehst das Ergebnis schon beim Ziehen.

Vektorisieren gibt es vorerst auf dem Mac. Bezzle für Windows öffnet und bearbeitet das Ergebnis wie jedes andere Design.

### fr: Une image devient des formes.

Vectoriser transforme une image en formes que tu peux modifier : un logo, une illustration, un dessin. Choisis l’image, choisis Vectoriser, et elle se trouve dans ton design sous forme de calques, avec des lignes droites, des angles nets et des courbes lisses.

- **Des formes là où était l’image.** L’image devient un groupe au même endroit et à la même taille : des rectangles et des ellipses là où elle en montre, des tracés pour tout le reste, chacun dans sa couleur. Change une couleur, déplace un point, agrandis autant que tu veux.
- **Pour les images que tu as vraiment.** Un logo enregistré en JPEG, une image petite ou floue : les bords droits deviennent des lignes simples, les lignes fines restent entières, et ce que la compression a laissé le long des bords reste dehors.
- **Détail décide de ce que tu obtiens.** Sur la carte Vecteur, Détail va de quelques formes franches à la moindre petite chose de l’image. À côté, tu règles le nombre de couleurs et la fidélité des contours, et tu vois le résultat pendant que tu fais glisser.

Vectoriser est sur le Mac pour l’instant. Bezzle pour Windows ouvre et modifie le résultat comme n’importe quel design.

### it: Un’immagine diventa forme.

Vettorizza trasforma un’immagine in forme che puoi modificare: un logo, un’illustrazione, un disegno. Scegli l’immagine, scegli Vettorizza, e si trova nel tuo design come livelli, con linee dritte, angoli netti e curve morbide.

- **Forme dove c’era l’immagine.** L’immagine diventa un gruppo nello stesso punto e alla stessa dimensione: rettangoli ed ellissi dove ne mostra, tracciati per tutto il resto, ognuno nel suo colore. Cambia un colore, sposta un punto, ingrandisci quanto vuoi.
- **Per le immagini che hai davvero.** Un logo salvato in JPEG, un’immagine piccola o sfocata: i bordi dritti diventano linee singole, le linee sottili restano intere, e ciò che la compressione ha lasciato lungo i bordi resta fuori.
- **Dettaglio decide quanto ottieni.** Nella scheda Vettore, Dettaglio va da poche forme decise a ogni piccola cosa dell’immagine. Accanto imposti quanti colori ci sono e quanto da vicino seguono i contorni, e vedi il risultato mentre trascini.

Vettorizza è sul Mac per ora. Bezzle per Windows apre e modifica il risultato come qualsiasi altro design.

## 1.5.3 · 2026-11-09

### en: Bezzle on Windows now rests while you do.

On a PC, Bezzle now uses next to nothing of the processor while you are not working, also with a shared design open, so your computer stays cool and quiet and its battery lasts longer.

- **Quiet in the background.** Before, Bezzle on Windows kept the processor busy for as long as it was open, more so in a shared design. Now it wakes only when there is something to do.
- **Quicker to pick.** Picking a layer on a PC brings the panels up to date at once.
- **Whole numbers on the Rulers.** The numbers at the edges of what you picked always fit on the Rulers now, instead of being cut short.

### de: Bezzle ruht auf Windows jetzt, wenn du ruhst.

Auf einem PC braucht Bezzle jetzt kaum noch Rechenleistung, solange du nicht arbeitest, auch mit einem geteilten Design, so bleibt dein Computer kühl und leise, und sein Akku hält länger.

- **Ruhig im Hintergrund.** Bisher hielt Bezzle auf Windows den Prozessor beschäftigt, solange es offen war, in einem geteilten Design noch mehr. Jetzt wird es nur wach, wenn es etwas zu tun gibt.
- **Schneller auswählen.** Wählst du auf einem PC eine Ebene aus, sind die Seitenleisten sofort auf dem neuesten Stand.
- **Ganze Zahlen auf den Linealen.** Die Zahlen an den Kanten deiner Auswahl passen jetzt immer auf die Lineale, statt abgeschnitten zu werden.

### fr: Bezzle sur Windows se repose maintenant quand tu te reposes.

Sur un PC, Bezzle n’utilise maintenant presque plus le processeur tant que tu ne travailles pas, même avec un design partagé ouvert : ton ordinateur reste frais et silencieux, et sa batterie dure plus longtemps.

- **Discret en arrière-plan.** Jusqu’ici, Bezzle sur Windows occupait le processeur tant qu’il était ouvert, plus encore dans un design partagé. Maintenant, il ne se réveille que lorsqu’il y a quelque chose à faire.
- **Sélection plus rapide.** Quand tu sélectionnes un calque sur un PC, les panneaux sont à jour tout de suite.
- **Des nombres entiers sur les Règles.** Les nombres aux bords de ta sélection tiennent maintenant toujours sur les Règles, au lieu d’être coupés.

### it: Bezzle su Windows ora riposa quando riposi tu.

Su un PC, Bezzle ora usa quasi nulla del processore mentre non lavori, anche con un design condiviso aperto, così il computer resta fresco e silenzioso e la batteria dura di più.

- **Tranquillo in sottofondo.** Prima Bezzle su Windows teneva occupato il processore finché restava aperto, ancora di più in un design condiviso. Ora si sveglia solo quando c’è qualcosa da fare.
- **Selezione più rapida.** Quando selezioni un livello su un PC, i pannelli si aggiornano subito.
- **Numeri interi sui Righelli.** I numeri ai bordi della tua selezione ora entrano sempre nei Righelli, invece di essere tagliati.

## 1.5.2 · 2026-11-09

### en: When you work together, pointers from Windows now move smoothly.

The pointers of people working on Windows now glide across a shared design, also while they drag a layer, instead of stopping and jumping.

- **Your pointer as it moves.** On a PC, Bezzle now tells the others where your pointer is many times a second, also while you drag, so they see where you are and what you move as it happens.
- **Smoother dragging on Windows.** A layer you drag on a PC follows your hand closely, and the numbers on the Frame card keep up with it.

### de: Wenn ihr zusammenarbeitet, bewegen sich Zeiger von Windows jetzt ruhig.

Die Zeiger von Leuten auf Windows gleiten jetzt über ein geteiltes Design, auch während sie eine Ebene ziehen, statt stehen zu bleiben und zu springen.

- **Dein Zeiger, wie er sich bewegt.** Auf einem PC sagt Bezzle den anderen jetzt viele Male pro Sekunde, wo dein Zeiger ist, auch während du ziehst. So sehen sie, wo du bist und was du bewegst, genau dann, wenn es geschieht.
- **Flüssiger ziehen auf Windows.** Eine Ebene, die du auf einem PC ziehst, folgt deiner Hand dicht, und die Zahlen auf der Karte Frame halten mit.

### fr: Quand tu travailles avec d’autres, les pointeurs venus de Windows bougent maintenant en douceur.

Les pointeurs des personnes qui travaillent sur Windows glissent maintenant sur un design partagé, même pendant qu’elles font glisser un calque, au lieu de s’arrêter et de sauter.

- **Ton pointeur tel qu’il bouge.** Sur un PC, Bezzle indique maintenant aux autres où se trouve ton pointeur plusieurs fois par seconde, même pendant que tu fais glisser, pour qu’ils voient où tu es et ce que tu déplaces au moment même.
- **Des glissements plus fluides sur Windows.** Un calque que tu fais glisser sur un PC suit ta main de près, et les chiffres de la carte Cadre suivent le mouvement.

### it: Quando lavori con altri, i puntatori da Windows ora si muovono fluidi.

I puntatori di chi lavora su Windows ora scorrono su un design condiviso, anche mentre trascinano un livello, invece di fermarsi e saltare.

- **Il tuo puntatore mentre si muove.** Su un PC, Bezzle ora dice agli altri dove si trova il tuo puntatore molte volte al secondo, anche mentre trascini, così vedono dove sei e cosa sposti nel momento in cui accade.
- **Trascinamenti più fluidi su Windows.** Un livello che trascini su un PC segue da vicino la tua mano, e i numeri della scheda Frame tengono il passo.

## 1.5.1 · 2026-11-08

### en: Bezzle on Windows sets text and exports as the Mac does.

A design now looks the same on a PC as on a Mac in more places: in its words, in what you export and in its photos.

- **Text as on the Mac.** Justified text spreads the way the Mac spreads it, tabs stop where the Mac's do, Hebrew and Arabic read from right to left, and Arial, Georgia, Times New Roman and Courier New are drawn in Windows' own fonts.
- **Exports that match.** JPEGs come out as the Mac writes them at every quality, and gradients in layers with lowered opacity stay in place in a PDF opened on a Mac.
- **Photos keep their colours.** Display P3 photos keep their wide colours when you use Remove Background or develop them, and HDR photos look as they do on the Mac.
- **Photos develop on their way.** When someone shares a design with you, a photo still on its way shows as developing paper and comes into focus when it arrives, as on the Mac.

Also in this update: on the Mac, an AI app connected to Bezzle now duplicates designs when your Mac is set to German, French or Italian too.

### de: Bezzle setzt Text und exportiert auf Windows wie auf dem Mac.

Ein Design sieht auf einem PC jetzt an noch mehr Stellen gleich aus wie auf einem Mac: in seinen Worten, in allem, was du exportierst, und in seinen Fotos.

- **Text wie auf dem Mac.** Blocksatz verteilt sich so, wie der Mac ihn verteilt, Tabulatoren halten dort, wo sie auf dem Mac halten, Hebräisch und Arabisch laufen von rechts nach links, und Arial, Georgia, Times New Roman und Courier New erscheinen in den Schriften von Windows selbst.
- **Exporte, die passen.** JPEGs entstehen in jeder Qualität so, wie der Mac sie schreibt, und Verläufe in Ebenen mit weniger Deckkraft bleiben an ihrem Platz, wenn du ein PDF auf einem Mac öffnest.
- **Fotos behalten ihre Farben.** Fotos in Display P3 behalten ihre weiten Farben, wenn du Hintergrund entfernen nutzt oder sie entwickelst, und HDR-Fotos sehen aus wie auf dem Mac.
- **Fotos entwickeln sich unterwegs.** Teilt jemand ein Design mit dir, zeigt sich ein Foto, das noch unterwegs ist, als Fotopapier, das sich entwickelt, und wird scharf, sobald es ankommt, wie auf dem Mac.

Außerdem in diesem Update: Auf dem Mac dupliziert eine mit Bezzle verbundene KI-App Designs jetzt auch, wenn dein Mac auf Deutsch, Französisch oder Italienisch eingestellt ist.

### fr: Sur Windows, Bezzle compose le texte et exporte comme sur le Mac.

Un design est maintenant identique sur un PC et sur un Mac à plus d’endroits encore, dans ses mots, dans ce que tu exportes et dans ses photos.

- **Le texte comme sur le Mac.** Le texte justifié se répartit comme sur le Mac, les tabulations s’arrêtent là où le Mac les arrête, l’hébreu et l’arabe se lisent de droite à gauche, et Arial, Georgia, Times New Roman et Courier New s’affichent dans les polices de Windows lui-même.
- **Des exports identiques.** Les JPEG sortent comme le Mac les écrit, à chaque qualité, et les dégradés dans les calques à opacité réduite restent à leur place dans un PDF ouvert sur un Mac.
- **Les photos gardent leurs couleurs.** Les photos en Display P3 gardent leurs couleurs étendues quand tu utilises Supprimer l’arrière-plan ou que tu les développes, et les photos HDR ont le même aspect que sur le Mac.
- **Les photos se révèlent en chemin.** Quand quelqu’un partage un design avec toi, une photo encore en route apparaît comme un papier photo qui se révèle, puis devient nette à son arrivée, comme sur le Mac.

Également dans cette mise à jour, sur le Mac, une app d’IA connectée à Bezzle duplique maintenant les designs même quand ton Mac est réglé en allemand, en français ou en italien.

### it: Su Windows, Bezzle compone il testo ed esporta come sul Mac.

Un design ora è uguale su un PC e su un Mac in ancora più punti, nelle sue parole, in quello che esporti e nelle sue foto.

- **Il testo come sul Mac.** Il testo giustificato si distribuisce come sul Mac, le tabulazioni si fermano dove si fermano sul Mac, l’ebraico e l’arabo si leggono da destra a sinistra, e Arial, Georgia, Times New Roman e Courier New appaiono nei caratteri di Windows stesso.
- **Esportazioni identiche.** I JPEG escono come li scrive il Mac, a ogni qualità, e le sfumature nei livelli con opacità ridotta restano al loro posto in un PDF aperto su un Mac.
- **Le foto mantengono i loro colori.** Le foto in Display P3 mantengono i loro colori ampi quando usi Rimuovi sfondo o le sviluppi, e le foto HDR appaiono come sul Mac.
- **Le foto si sviluppano per strada.** Quando qualcuno condivide un design con te, una foto ancora in arrivo appare come carta fotografica che si sviluppa e diventa nitida quando arriva, come sul Mac.

Anche in questo aggiornamento, sul Mac, un’app di IA collegata a Bezzle ora duplica i design anche quando il tuo Mac è impostato in tedesco, francese o italiano.

## 1.5 · 2026-11-08

### en: Bezzle comes to Windows.

Bezzle is now a free app for Windows PCs too, with the same designs as on the Mac. Whoever you work with, on a Mac or a PC, you open the same design and work on it together.

- **One design on a Mac and a PC.** A design shared by link opens on either, you see each other at work live, and a design in a shared folder stays one design, whichever computer changes it.
- **Share links on bezzle.ch.** Copy Link now gives a bezzle.ch link, which anyone with Bezzle opens on a Mac or a PC. Links you sent before still open.
- **The Frame card is open from the start.** When you pick a layer, its size and place are right there, and they are again when you come back from Prototype.

### de: Bezzle gibt es jetzt auch für Windows.

Bezzle ist jetzt auch eine kostenlose App für Windows-PCs, mit denselben Designs wie auf dem Mac. Mit wem du auch arbeitest, ob am Mac oder am PC, ihr öffnet dasselbe Design und arbeitet gemeinsam daran.

- **Ein Design auf Mac und PC.** Ein per Link geteiltes Design öffnet sich auf beiden, ihr seht einander live arbeiten, und ein Design in einem geteilten Ordner bleibt ein Design, egal welcher Computer es ändert.
- **Links zum Teilen auf bezzle.ch.** Link kopieren gibt jetzt einen Link auf bezzle.ch, den alle mit Bezzle auf Mac oder PC öffnen. Links, die du früher geschickt hast, öffnen sich weiterhin.
- **Die Karte Frame ist von Anfang an offen.** Wählst du eine Ebene, siehst du gleich ihre Größe und Lage, und wieder, wenn du von Prototyp zurückkommst.

### fr: Bezzle arrive sur Windows.

Bezzle est maintenant aussi une app gratuite pour les PC Windows, avec les mêmes designs que sur le Mac. Avec qui que tu travailles, sur un Mac ou un PC, vous ouvrez le même design et y travaillez ensemble.

- **Un design sur Mac et PC.** Un design partagé par lien s’ouvre sur l’un comme sur l’autre, vous vous voyez travailler en direct, et un design dans un dossier partagé reste un seul design, quel que soit l’ordinateur qui le modifie.
- **Les liens de partage sur bezzle.ch.** Copier le lien donne maintenant un lien bezzle.ch, que tout le monde ouvre avec Bezzle sur Mac ou PC. Les liens que tu as envoyés avant s’ouvrent toujours.
- **La carte Cadre est ouverte dès le départ.** Quand tu choisis un calque, sa taille et sa place sont tout de suite là, et elles le sont encore quand tu reviens de Prototype.

### it: Bezzle arriva su Windows.

Bezzle è ora anche un’app gratuita per i PC Windows, con gli stessi design del Mac. Con chiunque tu lavori, su un Mac o su un PC, aprite lo stesso design e ci lavorate insieme.

- **Un design su Mac e PC.** Un design condiviso tramite link si apre su entrambi, vi vedete lavorare in diretta, e un design in una cartella condivisa resta un solo design, qualunque computer lo modifichi.
- **I link di condivisione su bezzle.ch.** Copia link ora dà un link bezzle.ch, che chiunque abbia Bezzle apre su Mac o PC. I link che hai mandato prima si aprono ancora.
- **La scheda Frame è aperta fin dall’inizio.** Quando scegli un livello, la sua dimensione e posizione sono subito lì, e lo sono di nuovo quando torni da Prototipo.

## 1.4.2 · 2026-11-06

### en: Designs in a shared folder stay one design.

When someone renames or moves a design in a shared Google Drive or Dropbox folder while you have it open, Bezzle now follows it. You all keep working in the same design, and nobody ends up alone in a copy.

- **Designs shared with you keep their name.** Rename is off for a design someone shared with you by link, so it stays the one everybody knows.
- **Text holds still while you type.** The letters no longer jump sideways with each key, however the text is aligned.
- **Long rows of styles fold away.** When a design has many styles, a card shows the first few and how many more there are, so its own settings come right after. One click shows them all, and Fewer folds them away again.
- **Menus stay open on the trackpad.** A right click with two fingers opens Bezzle's menu, and it stays open the first time.

### de: Designs in einem geteilten Ordner bleiben ein Design.

Benennt jemand ein Design in einem geteilten Ordner von Google Drive oder Dropbox um oder verschiebt es, während du es offen hast, geht Bezzle jetzt mit. Ihr arbeitet alle im selben Design weiter, und niemand landet allein in einer Kopie.

- **Mit dir geteilte Designs behalten ihren Namen.** Umbenennen ist aus bei einem Design, das jemand per Link mit dir geteilt hat. So bleibt es das, das alle kennen.
- **Text hält beim Tippen still.** Die Buchstaben springen nicht mehr bei jeder Taste zur Seite, wie auch immer der Text ausgerichtet ist.
- **Lange Reihen von Stilen klappen sich weg.** Hat ein Design viele Stile, zeigt eine Karte die ersten paar und wie viele weitere es gibt, damit ihre eigenen Einstellungen gleich folgen. Ein Klick zeigt alle, und Weniger klappt sie wieder weg.
- **Menüs bleiben auf dem Trackpad offen.** Ein Rechtsklick mit zwei Fingern öffnet das Menü von Bezzle, und es bleibt gleich beim ersten Mal offen.

### fr: Les designs d’un dossier partagé restent un seul design.

Quand quelqu’un renomme ou déplace un design dans un dossier partagé de Google Drive ou Dropbox pendant que tu l’as ouvert, Bezzle le suit maintenant. Vous continuez tous à travailler dans le même design, et personne ne se retrouve seul dans une copie.

- **Les designs partagés avec toi gardent leur nom.** Renommer est désactivé pour un design que quelqu’un a partagé avec toi par lien. Il reste ainsi celui que tout le monde connaît.
- **Le texte reste immobile pendant que tu tapes.** Les lettres ne sautent plus de côté à chaque touche, quel que soit l’alignement du texte.
- **Les longues rangées de styles se replient.** Quand un design a beaucoup de styles, une carte montre les premiers et combien il y en a encore, pour que ses propres réglages suivent tout de suite. Un clic les montre tous, et Moins les replie de nouveau.
- **Les menus restent ouverts sur le trackpad.** Un clic droit à deux doigts ouvre le menu de Bezzle, et il reste ouvert dès la première fois.

### it: I design in una cartella condivisa restano un solo design.

Quando qualcuno rinomina o sposta un design in una cartella condivisa di Google Drive o Dropbox mentre lo hai aperto, ora Bezzle lo segue. Continuate tutti a lavorare nello stesso design, e nessuno resta da solo in una copia.

- **I design condivisi con te tengono il loro nome.** Rinomina è disattivato per un design che qualcuno ha condiviso con te tramite link. Così resta quello che tutti conoscono.
- **Il testo sta fermo mentre scrivi.** Le lettere non saltano più di lato a ogni tasto, comunque sia allineato il testo.
- **Le lunghe file di stili si ripiegano.** Quando un design ha molti stili, una scheda mostra i primi e quanti ce ne sono ancora, così le sue impostazioni seguono subito. Un clic li mostra tutti, e Meno li ripiega di nuovo.
- **I menu restano aperti sul trackpad.** Un clic destro con due dita apre il menu di Bezzle, e resta aperto già la prima volta.

## 1.4.1 · 2026-11-05

### en: Rename an artboard right where it is.

Double click the name over an artboard and type a new one. Return keeps it, and Escape leaves the name as it was.

- **Designs open with room to work.** When you open a design, the window now takes all of the screen the menu bar and the Dock leave free. On a very large display it stops at a comfortable size, in the middle.

### de: Benenne eine Zeichenfläche direkt dort um, wo sie liegt.

Doppelklicke auf den Namen über einer Zeichenfläche und tippe einen neuen. Mit Return behältst du ihn, mit Esc bleibt der alte Name.

- **Designs öffnen sich mit Platz zum Arbeiten.** Öffnest du ein Design, nimmt das Fenster jetzt den ganzen Bildschirm ein, den Menüleiste und Dock frei lassen. Auf einem sehr großen Display hört es bei einer angenehmen Größe auf und steht in der Mitte.

### fr: Renomme un plan de travail là où il se trouve.

Double-clique sur le nom au-dessus d’un plan de travail et tape le nouveau. Retour le garde, Échap laisse le nom tel qu’il était.

- **Les designs s’ouvrent avec de la place pour travailler.** Quand tu ouvres un design, la fenêtre prend maintenant tout l’écran que laissent libres la barre des menus et le Dock. Sur un très grand écran, elle s’arrête à une taille confortable, au centre.

### it: Rinomina una tavola da disegno proprio dove si trova.

Fai doppio clic sul nome sopra una tavola da disegno e scrivi quello nuovo. Ritorno a capo lo conferma, Esc lascia il nome com’era.

- **I design si aprono con spazio per lavorare.** Quando apri un design, la finestra ora occupa tutto lo schermo lasciato libero dalla barra dei menu e dal Dock. Su un display molto grande si ferma a una dimensione comoda, al centro.

## 1.4 · 2026-11-05

### en: Share a design with anyone, by link.

Share… now offers Copy Link. Whoever opens the link can work on the design with you, on any Mac, wherever you keep it. Nobody needs iCloud or an account of any kind.

- **Only those with the link can read it.** The design is sealed on your Mac before it leaves, and Bezzle's server keeps it that way, so the others can go on working while your Mac is off.
- **You decide how long.** Stop Sharing… in the same menu ends it, and everyone else keeps the design as it is then, read only. Moving a design you shared to the Trash asks first, as it ends sharing too.
- **Designs in Google Drive or Dropbox stay whole.** Several people can have the same file open from a shared folder, and nobody's changes are written over. You see each other at work, as in a design shared by link.

Designs shared through iCloud are no longer kept in step. Your own are yours again: share them by link to go on working on them together. Those others shared with you stay as they last were, read only, and Save a Copy keeps one for you.

### de: Teile ein Design mit allen, per Link.

Teilen … bietet jetzt Link kopieren. Wer den Link öffnet, arbeitet mit dir am Design, auf jedem Mac und ganz gleich, wo du es aufbewahrst. Niemand braucht dafür iCloud oder irgendein Konto.

- **Nur wer den Link hat, kann es lesen.** Das Design wird auf deinem Mac versiegelt, bevor es ihn verlässt, und so bewahrt es der Server von Bezzle auf. Die anderen arbeiten also weiter, auch wenn dein Mac aus ist.
- **Du bestimmst, wie lange.** Mit Teilen beenden … im selben Menü ist Schluss, und alle anderen behalten das Design so, wie es dann ist, nur zum Ansehen. Legst du ein Design, das du teilst, in den Papierkorb, fragt Bezzle vorher, denn damit endet auch das Teilen.
- **Designs in Google Drive oder Dropbox bleiben ganz.** Mehrere Personen können dieselbe Datei aus einem geteilten Ordner offen haben, und niemandes Änderungen werden überschrieben. Ihr seht einander bei der Arbeit, wie in einem per Link geteilten Design.

Über iCloud geteilte Designs werden nicht mehr abgeglichen. Deine eigenen gehören wieder dir: Teile sie per Link, um weiter gemeinsam daran zu arbeiten. Die, die andere mit dir geteilt haben, bleiben, wie sie zuletzt waren, nur zum Ansehen, und mit Kopie sichern behältst du eine für dich.

### fr: Partage un design avec qui tu veux, par lien.

Partager… propose maintenant Copier le lien. La personne qui ouvre le lien travaille avec toi sur le design, sur n’importe quel Mac, où que tu le gardes. Personne n’a besoin d’iCloud ni d’aucun compte.

- **Seuls ceux qui ont le lien peuvent le lire.** Le design est scellé sur ton Mac avant de le quitter, et le serveur de Bezzle le garde ainsi : les autres continuent à travailler même quand ton Mac est éteint.
- **C’est toi qui décides combien de temps.** Arrêter le partage… dans le même menu y met fin, et tous les autres gardent le design tel qu’il est alors, en lecture seule. Placer dans la corbeille un design que tu partages te demande d’abord, car cela met fin au partage aussi.
- **Les designs dans Google Drive ou Dropbox restent entiers.** Plusieurs personnes peuvent ouvrir le même fichier depuis un dossier partagé, et les modifications de personne ne sont écrasées. Vous vous voyez travailler, comme dans un design partagé par lien.

Les designs partagés par iCloud ne sont plus synchronisés. Les tiens redeviennent à toi : partage-les par lien pour continuer à y travailler ensemble. Ceux que d’autres ont partagés avec toi restent tels qu’ils étaient, en lecture seule, et Enregistrer une copie t’en garde une.

### it: Condividi un design con chi vuoi, tramite link.

Condividi… ora offre Copia link. Chi apre il link lavora al design con te, su qualsiasi Mac, ovunque tu lo tenga. Nessuno ha bisogno di iCloud né di alcun account.

- **Solo chi ha il link può leggerlo.** Il design viene sigillato sul tuo Mac prima di lasciarlo, e il server di Bezzle lo conserva così: gli altri continuano a lavorare anche quando il tuo Mac è spento.
- **Decidi tu per quanto.** Interrompi condivisione… nello stesso menu la chiude, e tutti gli altri tengono il design com’è in quel momento, in sola lettura. Se sposti nel Cestino un design che condividi, Bezzle chiede prima, perché così finisce anche la condivisione.
- **I design in Google Drive o Dropbox restano interi.** Più persone possono avere aperto lo stesso file da una cartella condivisa, e le modifiche di nessuno vengono sovrascritte. Vi vedete lavorare, come in un design condiviso tramite link.

I design condivisi tramite iCloud non vengono più sincronizzati. I tuoi tornano tuoi: condividili tramite link per continuare a lavorarci insieme. Quelli che altri hanno condiviso con te restano com’erano, in sola lettura, e Salva una copia te ne tiene una.

## 1.3.3 · 2026-11-05

### en: Invitations that work from any mail or chat.

Share now offers Copy Invitation Link. Paste the link into any mail, chat or message: whoever opens it gets to the design in Bezzle with one click, in any browser, whatever iCloud account their Mac uses.

- **Anyone with the link can work on the design.** People… in the same menu shows who has it, and removes anyone you like.

### de: Einladungen, die aus jeder Mail und jedem Chat funktionieren.

Teilen bietet jetzt Einladungslink kopieren. Füge den Link in eine Mail, einen Chat oder eine Nachricht ein: Wer ihn öffnet, kommt mit einem Klick zum Design in Bezzle, in jedem Browser und egal, mit welchem Apple Account sein Mac bei iCloud angemeldet ist.

- **Alle mit dem Link können am Design mitarbeiten.** Unter Personen im selben Menü siehst du, wer es hat, und entfernst, wen du willst.

### fr: Des invitations qui marchent depuis n’importe quel e-mail ou chat.

Partager propose maintenant Copier le lien d’invitation. Colle le lien dans un e-mail, une discussion ou un message : la personne qui l’ouvre arrive au design dans Bezzle d’un clic, dans n’importe quel navigateur, quel que soit le compte iCloud de son Mac.

- **Toute personne ayant le lien peut travailler sur le design.** Personnes… dans le même menu montre qui l’a, et retire qui tu veux.

### it: Inviti che funzionano da qualsiasi mail o chat.

Condividi ora offre Copia link di invito. Incolla il link in una mail, una chat o un messaggio: chi lo apre arriva al design in Bezzle con un clic, in qualsiasi browser, con qualunque account iCloud abbia il suo Mac.

- **Chiunque abbia il link può lavorare al design.** Persone… nello stesso menu mostra chi ce l’ha e rimuove chi vuoi.

## 1.3.2 · 2026-11-05

### en: Invitations to shared designs find their way to Bezzle.

An invitation that opens in your browser instead of Bezzle can now be handed to Bezzle from the Bezzle website with one click. And when a shared design cannot be opened, Bezzle tells you why, for example that your Mac needs to be signed in to iCloud.

### de: Einladungen zu geteilten Designs finden zu Bezzle.

Öffnet sich eine Einladung in deinem Browser statt in Bezzle, gibst du sie jetzt auf der Website von Bezzle mit einem Klick an Bezzle weiter. Und lässt sich ein geteiltes Design nicht öffnen, sagt dir Bezzle, warum, etwa dass dein Mac bei iCloud angemeldet sein muss.

### fr: Les invitations aux designs partagés trouvent le chemin de Bezzle.

Quand une invitation s’ouvre dans ton navigateur au lieu de Bezzle, tu peux maintenant la passer à Bezzle d’un clic depuis le site de Bezzle. Et quand un design partagé ne peut pas s’ouvrir, Bezzle te dit pourquoi, par exemple que ton Mac doit être connecté à iCloud.

### it: Gli inviti ai design condivisi arrivano in Bezzle.

Quando un invito si apre nel browser invece che in Bezzle, ora puoi passarlo a Bezzle con un clic dal sito di Bezzle. E quando un design condiviso non si apre, Bezzle ti dice perché, per esempio che il tuo Mac deve aver effettuato l’accesso a iCloud.

## 1.3.1 · 2026-11-05

### en: New versions, shown as you open Bezzle.

When a new version is out, Bezzle now shows it with what's new as soon as you open it, and you choose when to install it. Until now it was put in place quietly when you quit, without a word.

### de: Neue Versionen, sobald du Bezzle öffnest.

Gibt es eine neue Version, zeigt Bezzle sie dir jetzt gleich beim Öffnen, mit allem, was neu ist, und du entscheidest, wann du sie installierst. Bisher wurde sie beim Beenden still und ohne Hinweis eingesetzt.

### fr: Les nouvelles versions, dès que tu ouvres Bezzle.

Quand une nouvelle version sort, Bezzle te la présente désormais dès que tu l’ouvres, avec ses nouveautés, et tu choisis quand l’installer. Jusqu’ici, elle s’installait discrètement quand tu quittais Bezzle, sans rien dire.

### it: Le nuove versioni, appena apri Bezzle.

Quando esce una nuova versione, Bezzle ora te la mostra appena lo apri, con tutte le novità, e scegli tu quando installarla. Finora veniva installata in silenzio alla chiusura, senza avvisarti.

## 1.3 · 2026-11-05

### en: Your designs, in the folder you choose.

Bezzle can now keep your designs in any folder you like, such as one in iCloud Drive or with the rest of a project. The designs you have go along.

- **Choose the folder.** Bezzle › Designs Folder… or the folder beside Your designs on the home screen lets you pick it. From then on, new designs and imported files are saved there, and Bezzle remembers your choice.
- **Your designs come along.** Bezzle offers to move the designs you already have, even those open in a tab. Each keeps its place on the home screen, and shared designs stay shared. Choose Leave Them, and they stay where they are and on the home screen all the same.
- **A folder you already use.** Choose a folder that holds designs already, and every one of them appears on the home screen.

Also in this update: a design you open from a folder inside your designs folder now shows on the home screen too.

### de: Deine Designs, in dem Ordner, den du wählst.

Bezzle bewahrt deine Designs jetzt in jedem Ordner auf, den du möchtest, etwa in iCloud Drive oder bei den übrigen Dateien eines Projekts. Deine bisherigen Designs ziehen mit um.

- **Ordner wählen.** Unter Bezzle › Designordner … oder mit einem Klick auf den Ordner neben Deine Designs auf der Startseite wählst du ihn aus. Neue Designs und importierte Dateien landen ab dann dort, und Bezzle merkt sich deine Wahl.
- **Deine Designs kommen mit.** Bezzle bietet dir an, deine Designs zu verschieben, auch die, die gerade in einem Tab offen sind. Jedes behält seinen Platz auf der Startseite, und geteilte Designs bleiben geteilt. Mit Dort lassen bleiben sie, wo sie sind, und trotzdem auf der Startseite.
- **Ein Ordner, den du schon nutzt.** Wählst du einen Ordner, in dem schon Designs liegen, erscheinen sie alle auf der Startseite.

Außerdem in diesem Update: Öffnest du ein Design aus einem Unterordner deines Designordners, erscheint es jetzt auch auf der Startseite.

### fr: Tes designs, dans le dossier de ton choix.

Bezzle peut désormais garder tes designs dans le dossier que tu veux, par exemple dans iCloud Drive ou avec le reste d’un projet. Les designs que tu as déjà y vont avec toi.

- **Choisis le dossier.** Bezzle › Dossier des designs… ou le dossier à côté de Vos designs sur l’accueil te permet de le choisir. Dès lors, les nouveaux designs et les fichiers importés y sont enregistrés, et Bezzle s’en souvient.
- **Tes designs suivent.** Bezzle te propose de déplacer les designs que tu as déjà, même ceux ouverts dans un onglet. Chacun garde sa place sur l’accueil, et les designs partagés restent partagés. Avec Les laisser, ils restent où ils sont, et toujours sur l’accueil.
- **Un dossier que tu utilises déjà.** Choisis un dossier qui contient déjà des designs, et ils apparaissent tous sur l’accueil.

Aussi dans cette mise à jour : un design que tu ouvres depuis un dossier rangé dans ton dossier des designs apparaît désormais aussi sur l’accueil.

### it: I tuoi design, nella cartella che scegli tu.

Bezzle ora può tenere i tuoi design in qualsiasi cartella, per esempio in iCloud Drive o insieme al resto di un progetto. I design che hai già vengono con te.

- **Scegli la cartella.** Bezzle › Cartella dei design… oppure la cartella accanto a I tuoi design nella Home ti permette di sceglierla. Da quel momento i nuovi design e i file importati vengono salvati lì, e Bezzle si ricorda la tua scelta.
- **I tuoi design vengono con te.** Bezzle ti propone di spostare i design che hai già, anche quelli aperti in un pannello. Ognuno mantiene il suo posto nella Home, e i design condivisi restano condivisi. Con Lasciali lì restano dove sono, e sempre nella Home.
- **Una cartella che usi già.** Scegli una cartella che contiene già dei design, e compaiono tutti nella Home.

Anche in questo aggiornamento: un design che apri da una sottocartella della tua cartella dei design ora compare anche nella Home.

## 1.2 · 2026-11-05

### en: Text that behaves the way you know it.

Text boxes now work as they do in Adobe XD, so they never surprise you. You can also turn text into paths, find a font by typing its name, and rename designs from the home screen.

- **Text boxes as in Adobe XD.** A click makes text of Auto width, which grows as you type, and its one handle makes the letters bigger or smaller. Dragging out a box makes Auto height text that wraps: pull a side to wrap it differently, or its top or bottom to make it Fixed size. Then the handles change only the box, never the letters.
- **See when words don't fit.** When a box of Fixed size is too small for its words, its bottom handle turns red. Double-click that handle and the box fits its words again.
- **The Text tool stays in your hand.** Click again for the next text. New text takes the style of the text you have selected, and Esc puts the tool down.
- **Text into paths.** Object › Convert to Path (⌘8) now works on text too: the letters become shapes you can edit point by point, and look exactly as they did.
- **Find a font by typing.** Open the font menu in the Text card and type a few letters of its name.
- **Rename from the home screen.** Right-click a design and choose Rename. Open in a tab or shared with others, it follows its new name.

Also in this update: changing only the capitals of a design's name, such as menu to Menu, no longer adds a number to it.

### de: Text, der sich so verhält, wie du es kennst.

Textfelder funktionieren jetzt wie in Adobe XD und überraschen dich nicht mehr. Außerdem machst du Text zu Pfaden, findest eine Schrift, indem du ihren Namen tippst, und benennst Designs direkt auf der Startseite um.

- **Textfelder wie in Adobe XD.** Ein Klick setzt Text mit automatischer Breite, der beim Tippen mitwächst, und sein einziger Griff macht die Buchstaben größer oder kleiner. Ziehst du ein Feld auf, entsteht Text mit automatischer Höhe, der umbricht: Zieh an einer Seite, um ihn anders umzubrechen, oder oben oder unten für eine feste Größe. Dann ändern die Griffe nur noch das Feld, nie die Buchstaben.
- **Du siehst, wenn Wörter keinen Platz haben.** Ist ein Feld mit fester Größe zu klein für seinen Text, wird sein unterer Griff rot. Ein Doppelklick darauf macht das Feld wieder passend.
- **Das Textwerkzeug bleibt in der Hand.** Klick einfach weiter für den nächsten Text. Neuer Text übernimmt den Stil des ausgewählten, und Esc legt das Werkzeug wieder weg.
- **Text zu Pfaden.** Objekt › In Pfad umwandeln (⌘8) geht jetzt auch mit Text: Die Buchstaben werden zu Formen, die du Punkt für Punkt bearbeiten kannst, und sehen genau so aus wie vorher.
- **Schriften durch Tippen finden.** Öffne das Schriftmenü in der Karte Text und tipp ein paar Buchstaben ihres Namens.
- **Umbenennen auf der Startseite.** Klick mit der rechten Maustaste auf ein Design und wähle Umbenennen. Ist es in einem Tab offen oder mit anderen geteilt, trägt es dort gleich den neuen Namen.

Außerdem in diesem Update: Änderst du nur die Groß- und Kleinschreibung eines Namens, etwa menu zu Menu, bekommt das Design keine Nummer mehr angehängt.

### fr: Du texte qui se comporte comme tu en as l’habitude.

Les zones de texte fonctionnent désormais comme dans Adobe XD et ne te surprennent plus. Tu peux aussi transformer du texte en tracés, trouver une police en tapant son nom et renommer tes designs depuis l’accueil.

- **Des zones de texte comme dans Adobe XD.** Un clic crée du texte en largeur automatique, qui s’allonge à mesure que tu tapes, et son unique poignée agrandit ou réduit les lettres. Tracer un cadre crée du texte en hauteur automatique, renvoyé à la ligne : tire un côté pour couper les lignes ailleurs, ou le haut ou le bas pour passer en taille fixe. Les poignées ne changent alors que le cadre, jamais les lettres.
- **Tu vois quand des mots ne tiennent pas.** Quand un cadre de taille fixe est trop petit pour ses mots, sa poignée du bas devient rouge. Double-clique dessus et le cadre s’ajuste de nouveau à ses mots.
- **L’outil Texte reste en main.** Clique encore pour le texte suivant. Un nouveau texte reprend le style du texte sélectionné, et Échap repose l’outil.
- **Du texte en tracés.** Objet › Convertir en tracé (⌘8) marche désormais aussi sur le texte : les lettres deviennent des formes que tu modifies point par point, et restent exactement les mêmes à l’œil.
- **Trouver une police en tapant.** Ouvre le menu des polices dans la carte Texte et tape quelques lettres de son nom.
- **Renommer depuis l’accueil.** Fais un clic droit sur un design et choisis Renommer. Ouvert dans un onglet ou partagé avec d’autres, il prend aussitôt son nouveau nom.

Aussi dans cette mise à jour : changer seulement les majuscules d’un nom, par exemple menu en Menu, n’ajoute plus de numéro au design.

### it: Testo che si comporta come sei abituato.

Le caselle di testo ora funzionano come in Adobe XD e non ti sorprendono più. Puoi anche trasformare il testo in tracciati, trovare un font digitandone il nome e rinominare i design dalla Home.

- **Caselle di testo come in Adobe XD.** Un clic crea testo a larghezza automatica, che si allunga mentre scrivi, e la sua unica maniglia ingrandisce o rimpicciolisce le lettere. Trascinando un riquadro crei testo ad altezza automatica, che va a capo: tira un lato per andare a capo altrove, oppure il bordo in alto o in basso per renderlo a dimensione fissa. Allora le maniglie cambiano solo il riquadro, mai le lettere.
- **Vedi quando le parole non ci stanno.** Quando un riquadro a dimensione fissa è troppo piccolo per le sue parole, la sua maniglia in basso diventa rossa. Fai doppio clic su di essa e il riquadro torna su misura.
- **Lo strumento Testo resta in mano.** Fai di nuovo clic per il testo successivo. Il nuovo testo prende lo stile di quello selezionato, ed Esc posa lo strumento.
- **Testo in tracciati.** Oggetto › Converti in tracciato (⌘8) ora funziona anche sul testo: le lettere diventano forme che modifichi punto per punto, e restano identiche a prima.
- **Trova un font digitando.** Apri il menu dei font nella scheda Testo e digita qualche lettera del suo nome.
- **Rinomina dalla Home.** Fai clic destro su un design e scegli Rinomina. Se è aperto in un pannello o condiviso con altri, prende subito il nuovo nome.

Anche in questo aggiornamento: se cambi solo le maiuscole di un nome, per esempio da menu a Menu, il design non riceve più un numero.

## 1.1 · 2026-11-04

### en: Bezzle, now from its own website.

Bezzle is free to download from its website, and it keeps itself up to date.

- **Updates by itself.** Bezzle looks for a new version once a day, fetches it quietly and puts it in place the next time you quit. Bezzle › Check for Updates… looks right away.
- **Signed and notarized.** Apple checks every download, and every update is signed, so only a version made by us is ever installed.

### de: Bezzle, jetzt direkt von seiner Website.

Bezzle gibt es kostenlos auf seiner Website, und es hält sich selbst auf dem neuesten Stand.

- **Updates von selbst.** Bezzle schaut einmal am Tag nach einer neuen Version, lädt sie im Hintergrund und setzt sie ein, wenn du es das nächste Mal beendest. Bezzle › Nach Updates suchen … schaut sofort nach.
- **Signiert und beglaubigt.** Apple prüft jeden Download, und jedes Update ist signiert, sodass nur eine Version von uns installiert wird.

### fr: Bezzle, désormais sur son propre site.

Bezzle se télécharge gratuitement depuis son site, et il se tient à jour tout seul.

- **Mises à jour automatiques.** Bezzle cherche une nouvelle version une fois par jour, la télécharge en arrière-plan et l’installe la prochaine fois que tu le quittes. Bezzle › Rechercher des mises à jour… vérifie tout de suite.
- **Signé et notarié.** Apple vérifie chaque téléchargement, et chaque mise à jour est signée, si bien que seule une version faite par nous est installée.

### it: Bezzle, ora dal suo sito.

Bezzle si scarica gratis dal suo sito, e si tiene aggiornato da solo.

- **Aggiornamenti da solo.** Bezzle cerca una nuova versione una volta al giorno, la scarica in sottofondo e la installa la prossima volta che lo chiudi. Bezzle › Verifica aggiornamenti… controlla subito.
- **Firmato e autenticato.** Apple controlla ogni download, e ogni aggiornamento è firmato, così viene installata solo una versione fatta da noi.
