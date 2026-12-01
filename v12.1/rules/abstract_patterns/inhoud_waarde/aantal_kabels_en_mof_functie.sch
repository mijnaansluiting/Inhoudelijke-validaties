<?xml version="1.0" encoding="UTF-8"?>
<pattern xmlns ="http://purl.oclc.org/dsdl/schematron" id="aantal-kabels-en-mof-functie" abstract="true">
    <rule context="//nlcs:MSmof">     
        <let name="required_connections"
            value="ma:required-connections-for-mof-functie(nlcs:Functie)"/> 
        
        <let name="cable_amount_known"
            value="$required_connections gt -1"/>
        
        <assert id="mof_required_amount_of_cables_unknown"
            properties="scope rule-number severity object-type object-id"
            test="$cable_amount_known">
            <value-of select="ma:get-translation-and-replace-placeholders('cable-amount-unknown', [nlcs:Functie])"/>
        </assert>

        <let name="connected_mskabels"
            value="ma:touching-kabels(.)[self::nlcs:MSkabel]"/>
        
        <let name="connections"
            value="count($connected_mskabels)"/>
        
        <assert id="mof_connected_to_right_amount_of_cables"
                properties="scope rule-number severity object-type object-id"
            test="if($cable_amount_known) then $connections = $required_connections else true()">
            <value-of select="ma:get-translation-and-replace-placeholders('cable-amount-incorrect', [nlcs:Functie, string($required_connections), string($connections)])"/>
        </assert>
    </rule>

    <rule context="//nlcs:LSmof">
        <let name="required_connections"
            value="ma:required-connections-for-mof-functie(nlcs:Functie)"/> 

        <let name="cable_amount_known"
            value="$required_connections gt -1"/>

        <assert id="mof_required_amount_of_cables_unknown"
                properties="scope rule-number severity object-type object-id"
            test="$cable_amount_known">
            <value-of select="ma:get-translation-and-replace-placeholders('cable-amount-unknown', [nlcs:Functie])"/>
        </assert>

        <let name="connected_lskabels"
            value="ma:touching-kabels(.)[self::nlcs:LSkabel]"/>

        <let name="connections"
            value="count($connected_lskabels)"/>

        <assert id="mof_connected_to_right_amount_of_cables"
                properties="scope rule-number severity object-type object-id"
            test="if($cable_amount_known) then $connections = $required_connections else true()">
            <value-of select="ma:get-translation-and-replace-placeholders('cable-amount-incorrect', [nlcs:Functie, string($required_connections), string($connections)])"/>
        </assert>
    </rule>
    
    <rule context="//nlcs:Eaardmof">
        <let name="eaardmof"
            value="."/>
        
        <let name="connected_eaarddraden"
            value="ma:touching-kabels($eaardmof)[self::nlcs:Eaarddraad]"/>

        <assert id="eaardmof_connected_to_eaarddraad"
                properties="scope rule-number severity object-type object-id"
            test="not(empty($connected_eaarddraden))">
            <value-of select="ma:get-translation('eaardmof-not-connected-to-eaarddraad')"/>
        </assert>
    </rule>
</pattern>
