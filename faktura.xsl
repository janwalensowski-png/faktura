<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="html" encoding="UTF-8" indent="yes"/>
    <xsl:decimal-format name="pl" decimal-separator="," grouping-separator=" "/>
    <!-- Rekurencyjne sumowanie wartości wszystkich produktów (ilosc * cena_jedn) -->
    <xsl:template name="suma-wartosci">
        <xsl:param name="lista" select="/rachunek/produkty/produkt"/>
        <xsl:param name="akumulator" select="0"/>

        <xsl:choose>
            <xsl:when test="$lista">
                <xsl:variable name="biezacy" select="$lista[1]"/>
                <xsl:variable name="wartosc-biezacego" select="number($biezacy/ilosc) * number($biezacy/cena_jedn)"/>
                <xsl:call-template name="suma-wartosci">
                    <xsl:with-param name="lista" select="$lista[position() &gt; 1]"/>
                    <xsl:with-param name="akumulator" select="$akumulator + $wartosc-biezacego"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$akumulator"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template match="/rachunek">
        <xsl:variable name="suma-netto">
            <xsl:call-template name="suma-wartosci"/>
        </xsl:variable>
        <xsl:variable name="vat-proc" select="number(stawka_vat)"/>
        <xsl:variable name="kwota-vat" select="$suma-netto * ($vat-proc div 100)"/>
        <xsl:variable name="suma-brutto" select="$suma-netto + $kwota-vat"/>

        <html lang="pl">
            <head>
                <meta charset="UTF-8"/>
                <title>Rachunek nr <xsl:value-of select="naglowek/numer"/></title>
                <style>
                    * {
                        box-sizing: border-box;
                    }
                    body {
                        margin: 0;
                        padding: 20px;
                        background: #e9e9e9;
                        font-family: Arial, Helvetica, sans-serif;
                        font-size: 12px;
                        color: #111;
                    }
                    /* Kontener bazujący na obrazie faktura.webp jako tło */
                    .arkusz {
                        position: relative;
                        width: 794px;
                        min-height: 1123px;
                        margin: 0 auto;
                        background-color: #fff;
                        background-image: url('faktura.webp');
                        background-repeat: no-repeat;
                        background-position: top center;
                        background-size: 794px auto;
                        box-shadow: 0 4px 18px rgba(0, 0, 0, 0.25);
                        padding-bottom: 40px;
                    }

                    /* Pozycjonowanie pól względem szablonu faktura.webp */
                    .pole {
                        position: absolute;
                        font-weight: bold;
                        color: #1a0914;
                        white-space: nowrap;
                    }
                    .typ-dok { top: 24px; right: 26px; font-size: 10px; }
                    .data-miejsce { top: 53px; left: 345px; font-size: 11px; }
                    .rok-konc { top: 53px; right: 56px; font-size: 11px; }
                    .nr-rachunku { top: 82px; left: 535px; font-size: 14px; color: #fff; }

                    .sprzedawca-nazwa { top: 82px; left: 105px; font-size: 11px; }
                    .sprzedawca-adres { top: 126px; left: 105px; font-size: 10.5px; }
                    .sprzedawca-nip { top: 171px; left: 110px; font-size: 11px; }

                    .bank { top: 145px; left: 345px; font-size: 10.5px; }
                    .sp-zaplaty { top: 145px; left: 515px; font-size: 10.5px; }
                    .termin-zaplaty { top: 145px; right: 32px; font-size: 10.5px; }
                    .nr-konta { top: 173px; left: 395px; font-size: 11px; }

                    .nabywca-nazwa { top: 222px; left: 110px; font-size: 11px; }
                    .nabywca-adres { top: 256px; left: 115px; font-size: 10.5px; }
                    .nabywca-nip { top: 256px; right: 45px; font-size: 11px; }

                    /* Dynamiczna tabela produktów */
                    .sekcja-tabeli {
                        padding-top: 312px;
                        padding-left: 24px;
                        padding-right: 22px;
                    }
                    table.produkty {
                        width: 100%;
                        border-collapse: collapse;
                        background-color: rgba(255, 255, 255, 0.92);
                    }
                    table.produkty th {
                        background-color: #6b1546;
                        color: #ffffff;
                        font-size: 11px;
                        padding: 6px 4px;
                        border: 1px solid #6b1546;
                        text-align: center;
                    }
                    table.produkty td {
                        border: 1px solid #8c3b67;
                        padding: 6px 6px;
                        font-size: 11px;
                        vertical-align: middle;
                    }
                    .col-lp { width: 42px; text-align: center; }
                    .col-nazwa { text-align: left; }
                    .col-jm { width: 58px; text-align: center; }
                    .col-ilosc { width: 68px; text-align: right; }
                    .col-cena { width: 115px; text-align: right; }
                    .col-wartosc { width: 125px; text-align: right; }

                    /* Podsumowanie i podatek pod tabelą */
                    .podsumowanie-box {
                        margin-top: 12px;
                        margin-left: auto;
                        width: 340px;
                        background-color: rgba(255, 255, 255, 0.95);
                        border: 2px solid #6b1546;
                        padding: 10px 14px;
                    }
                    .podsumowanie-wiersz {
                        display: flex;
                        justify-content: space-between;
                        margin-bottom: 6px;
                        font-size: 12px;
                    }
                    .podsumowanie-wiersz.razem {
                        border-top: 2px solid #6b1546;
                        padding-top: 6px;
                        margin-top: 6px;
                        margin-bottom: 0;
                        font-size: 14px;
                        font-weight: bold;
                        color: #6b1546;
                    }
                </style>
            </head>
            <body>
                <div class="arkusz">
                    <!-- Nagłówek i dane stron -->
                    <div class="pole typ-dok"><xsl:value-of select="naglowek/typ"/></div>
                    <div class="pole data-miejsce">
                        <xsl:value-of select="naglowek/miejscowosc"/>, <xsl:value-of select="naglowek/data"/>
                    </div>
                    <div class="pole rok-konc"><xsl:value-of select="naglowek/rok_koncowka"/></div>
                    <div class="pole nr-rachunku"><xsl:value-of select="naglowek/numer"/></div>

                    <div class="pole sprzedawca-nazwa"><xsl:value-of select="sprzedawca/nazwa"/></div>
                    <div class="pole sprzedawca-adres"><xsl:value-of select="sprzedawca/adres"/></div>
                    <div class="pole sprzedawca-nip"><xsl:value-of select="sprzedawca/nr_ident"/></div>

                    <div class="pole bank"><xsl:value-of select="naglowek/bank"/></div>
                    <div class="pole sp-zaplaty"><xsl:value-of select="naglowek/sposob_zaplaty"/></div>
                    <div class="pole termin-zaplaty"><xsl:value-of select="naglowek/termin_zaplaty"/></div>
                    <div class="pole nr-konta"><xsl:value-of select="naglowek/nr_konta"/></div>

                    <div class="pole nabywca-nazwa"><xsl:value-of select="nabywca/nazwa"/></div>
                    <div class="pole nabywca-adres"><xsl:value-of select="nabywca/adres"/></div>
                    <div class="pole nabywca-nip"><xsl:value-of select="nabywca/nip"/></div>

                    <!-- Dynamiczna tabela z produktami -->
                    <div class="sekcja-tabeli">
                        <table class="produkty">
                            <thead>
                                <tr>
                                    <th class="col-lp">Lp.</th>
                                    <th class="col-nazwa">Nazwa towaru</th>
                                    <th class="col-jm">Jedn. miary</th>
                                    <th class="col-ilosc">Ilość</th>
                                    <th class="col-cena">Cena jedn.</th>
                                    <th class="col-wartosc">Wartość</th>
                                </tr>
                            </thead>
                            <tbody>
                                <xsl:for-each select="produkty/produkt">
                                    <xsl:variable name="wartosc" select="number(ilosc) * number(cena_jedn)"/>
                                    <tr>
                                        <td class="col-lp">
                                            <xsl:value-of select="position()"/>.
                                        </td>
                                        <td class="col-nazwa">
                                            <xsl:value-of select="nazwa"/>
                                        </td>
                                        <td class="col-jm">
                                            <xsl:value-of select="jm"/>
                                        </td>
                                        <td class="col-ilosc">
                                            <xsl:value-of select="ilosc"/>
                                        </td>
                                        <td class="col-cena">
                                            <xsl:value-of select="format-number(cena_jedn, '# ##0,00', 'pl')"/> zł
                                        </td>
                                        <td class="col-wartosc">
                                            <xsl:value-of select="format-number($wartosc, '# ##0,00', 'pl')"/> zł
                                        </td>
                                    </tr>
                                </xsl:for-each>
                            </tbody>
                        </table>

                        <!-- Podsumowanie: suma netto, podatek VAT i RAZEM brutto -->
                        <div class="podsumowanie-box">
                            <div class="podsumowanie-wiersz">
                                <span>Suma netto:</span>
                                <strong>
                                    <xsl:value-of select="format-number($suma-netto, '# ##0,00', 'pl')"/> zł
                                </strong>
                            </div>
                            <div class="podsumowanie-wiersz">
                                <span>Podatek VAT (<xsl:value-of select="$vat-proc"/>%):</span>
                                <strong>
                                    <xsl:value-of select="format-number($kwota-vat, '# ##0,00', 'pl')"/> zł
                                </strong>
                            </div>
                            <div class="podsumowanie-wiersz razem">
                                <span>RAZEM (brutto):</span>
                                <span>
                                    <xsl:value-of select="format-number($suma-brutto, '# ##0,00', 'pl')"/> zł
                                </span>
                            </div>
                        </div>
                    </div>
                </div>
            </body>
        </html>
    </xsl:template>
</xsl:stylesheet>
