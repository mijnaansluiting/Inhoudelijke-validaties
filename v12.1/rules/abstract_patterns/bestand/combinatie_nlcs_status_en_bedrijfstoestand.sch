<?xml version="1.0" encoding="UTF-8"?>
<pattern xmlns ="http://purl.oclc.org/dsdl/schematron" id="combinatie-nlcs-status-en-bedrijfstoestand" abstract="true">
    <rule context="//nlcs:Aaanlegtechniek | //nlcs:AbeschermingVlak | //nlcs:Akunstwerk | //nlcs:Amantelbuis | //nlcs:Eaarddraad | //nlcs:Eaardmof | //nlcs:Eaardpen | //nlcs:Eoliedrukinstallatie | //nlcs:Eoliedrukleiding | //nlcs:Gafsluiter | //nlcs:Gaftakzadel | //nlcs:GappendageOverig | //nlcs:Gblaasgatzadel | //nlcs:Geindstuk | //nlcs:Gisolatiestuk | //nlcs:Gleiding | //nlcs:Gleidingafblaas | //nlcs:Gmeetpunt | //nlcs:Gontspanningselement | //nlcs:Goverdrachtspunt | //nlcs:Govergangsstuk | //nlcs:Gsifon | //nlcs:Gstation | //nlcs:GtStuk | //nlcs:GverticaleBocht | //nlcs:HSkabel | //nlcs:HSmof | //nlcs:HSstation | //nlcs:KBanode | //nlcs:KBdrainage | //nlcs:KBgelijkrichter | //nlcs:KBmeetdraad | //nlcs:KBmeetpaal | //nlcs:KBobject | //nlcs:LSkabel | //nlcs:LSkast | //nlcs:LSmof | //nlcs:LSoverdrachtspunt | //nlcs:MSkabel | //nlcs:MSmof | //nlcs:MSoverdrachtspunt | //nlcs:MSstation | //nlcs:OVLoverdrachtspunt | //nlcs:Tbuis | //nlcs:TbuisAppendage | //nlcs:Tkabel | //nlcs:Tmof | //nlcs:Toverdrachtspunt | //nlcs:Tstation">
        <let name="bedrijfstoestand"
            value="string(nlcs:Bedrijfstoestand)"/>

        <let name="status"
            value="nlcs:Status"/>

        <let name="allowed_statuses"
            value="
                if ($bedrijfstoestand = 'VERLATEN') then
                    ['BESTAAND', 'REVISIE']
                else if ($bedrijfstoestand = 'RESERVE' or $bedrijfstoestand = 'IN BEDRIJF') then
                    ['BESTAAND', 'NIEUW', 'REVISIE']
                else if ($bedrijfstoestand = 'GEEN') then
                    ['VERWIJDERD']
                else
                    []"/>

        <let name="disallowed_statuses"
            value="$status[not(. = $allowed_statuses)]"/>

        <assert id="objects-have-allowed-status"
            test="empty($disallowed_statuses)"
            properties="rule-number severity object-type object-id">
            <value-of select="ma:get-translation-and-replace-placeholders('invalid-status-for-bedrijfstoestand', [$bedrijfstoestand, string-join($allowed_statuses, ', '), string-join($disallowed_statuses, ', ')])"/>
        </assert>
    </rule>
</pattern>
