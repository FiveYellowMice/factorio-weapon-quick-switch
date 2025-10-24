: ${INKSCAPE:=inkscape}

for i in {1..15}; do

echo $i >&2

$INKSCAPE --pipe --export-filename=overlay-$i.png --export-dpi=192 <<END
<?xml version="1.0" encoding="UTF-8" standalone="no"?>

<svg version="1.1" xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewport="0 0 64 64">
    <text style="
        font-size: 32px;
        line-height: 1.25;
        font-style: normal;
        font-variant: normal;
        font-weight: 600;
        font-stretch: normal;
        font-family: 'Noto Sans';
        text-align: start;
        letter-spacing: 0px;
        word-spacing: 0px;
        text-anchor: start;
        fill: #ffffff;
        stroke: #000000;
        stroke-width: 1px;
    " x="1.2px" y="25.2px">$i</text>
</svg>
END

done
