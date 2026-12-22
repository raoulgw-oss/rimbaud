set -eu
export HOME=/tmp
dest=../VignettesV3k
mkdir -p "$dest"
font=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
bold=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
titres=("Contact du talon" "Mise en charge" "Passage" "Relance" "Contact opposé" "Départ du pied" "Oscillation" "Préparation du contact")
for q in 0 1; do
 nom=Normal; x=45
 if ((q));then nom=Corpulent; x=714; fi
 args=()
 for i in {0..7};do
  a=$((24+402*(i%4))); b=$((156+680*(i/4)))
  args+=( -font "$bold" -pointsize 19 -fill '#20424a' -annotate +$a+$b "${titres[$i]}   $((i/4*50 + (i%4==0 ? 0 : (i%4==1 ? 10 : (i%4==2 ? 23 : 38))))) %" '(' rendus/pas$i.png -crop 648x1090+${x}+0 +repage -resize 390x ')' -geometry +$a+$((b+14)) -composite )
 done
 convert -size 1644x1530 xc:'#faf7ef' -font "$bold" -pointsize 42 -fill '#173c43' -annotate +24+60 "Marche   /   $nom" -font "$font" -pointsize 22 -annotate +24+103 "Humain V3     •     Étude 11     /     Un cycle de deux pas     /     Godot 4.8     •     Compatibilité" "${args[@]}" -quality 96 "$dest/$nom.jpg"
done
convert rendus/portrait{0,37}.png -resize 960x -append -quality 96 "$dest/Visages.jpg"
convert rendus/pas{0,1,2,3}.png -crop 1440x364+0+735 +repage -append -quality 96 "$dest/Appuis.jpg"
