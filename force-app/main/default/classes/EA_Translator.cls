/*
------------------------------------------------------------------------------------------------------------------------------

* @NAME         :  EA_Translator
* @DESCRIPTION  :  Translation For Picklist Values
* @AUTHOR       :  Ashwini Shirali
* @DATE         :  09/27/2024
* MODIFICATION LOG:
* DEVELOPER                   DATE                         DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
Muskan                      10/01/2024                  	Reason For Termination
------------------------------------------------------------------------------------------------------------------------------
*/
// Reason For Denial
public with sharing class EA_Translator {
    public String denialReason { get; set; }
    public String terminationReason { get; set; }
    public String language { get; set; }
    public Boolean reasonForHomeslessPresent { get; set; }
    public List<String> finalTranslatedHomelessReasons {get; set;}
    
    public List<String> getDenialReasonTranslations() {
        reasonForHomeslessPresent = false;
        List<String> separateDenialReasons = denialReason.split(';');
        List<String> translatedDenialReasons = new List<String>();
        List<String> translatedHomelessReasons = new List<String>();
        for (String reason : separateDenialReasons) {
            if(language == 'en_US'){
                if(reason.startsWith('You became homeless')){
					translatedHomelessReasons.add(reason);
                }
                else{
                    translatedDenialReasons.add(reason);
                }
            }
            else{
            if (reason.contains('You did not become homeless due to domestic violence, flood, fire, or natural disaster, "no fault" (foreclosure or condemnation) or excused fault (loss of income, medical expenses, etc.) eviction, or health and safety risk.')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou pa t vin sanzabri akòz vyolans domestik, inondasyon, dife, oswa katastwòf natirèl, "pa gen okenn fòt (sezi oswa kondanasyon) oswa fòt eskize (pèt revni, depans medikal, elatriye) ekspilsyon, oswa risk sante ak sekirite. 760 CMR 67.06(1)(a).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você não ficou sem moradia devido a violência doméstica, inundação, incêndio ou desastre natural, despejo "sem culpa" (execução hipotecária ou condenação) ou culpa justificada (perda de renda, despesas médicas etc.) ou risco à saúde e à segurança. 760 CMR 67.06(1)(a).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('No se quedó sin hogar debido a violencia doméstica, inundación, incendio o desastre natural, desalojo "sin culpa" (ejecución hipotecaria o condena) o con culpa justificada (pérdida de ingresos, gastos médicos, etc.), o riesgo de salud y seguridad. 760 CMR 67.06(1)(a).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ta fika sen kaza pamodi violênsia duméstiku, txeia, insêndiu ô katástrofe natural, dispeju “sen kulpa” (izekuson ipotekáriu ô kondenason) ô kulpa diskulpadu (perda di rendimentus, dispezas médikus, etc.) ô risku pa saúdi i siguransa. 760 CMR 67.06(1)(a).');
                }
            }
            else if (reason.contains('You did not complete required verifications within 30 days of EA presumptive placement. 760 CMR 67.06(1)(c).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou pa t ranpli verifikasyon obligatwa yo nan lespas 30 jou apre plasman prezime EA a. 760 CMR 67.06(1)(c).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você não concluiu as verificações necessárias no prazo de 30 dias a partir da suposta colocação do EA. 760 CMR 67.06(1)(c).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('No completó las verificaciones requeridas dentro de los 30 días posteriores a la colocación presunta de EA. 760 CMR 67.06(1)(c).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ka konpleta virifikasons nisisáriu dentu di 30 dias di puzisionamentu prizumidu di EA. 760 CMR 67.06(1)(c).');
                }
            }
            else if (reason.contains('You did not complete your application within 30 days of initial request for assistance. 760 CMR 67.06(1)(c).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou pa t ranpli aplikasyon w lan nan lespas 30 jou apre premye demann pou asistans lan. 760 CMR 67.06(1)(c).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você não concluiu as verificações necessárias no prazo de 30 dias a partir da suposta colocação do EA. 760 CMR 67.06(1)(c).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('No completó su solicitud dentro de los 30 días posteriores a la solicitud inicial de asistencia. 760 CMR 67.06(1)(c).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ka konpleta bu kandidatura na prazu di 30 dias dipós pididu inisial di asistênsia. 760 CMR 67.06(1)(c).');
                }
            }
            else if  (reason.contains('You did not provide basic verifications of identity (including Massachusetts residency) & relationship. 760 CMR 67.03(3).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou pa t bay verifikasyon debaz idantite (ki gen ladan rezidans Massachusetts) & relasyon. 760 CMR 67.03(3).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você não forneceu comprovações básicas de identidade (incluindo residência em Massachusetts) e relacionamento.  760 CMR 67.03(3).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('No proporcionó verificaciones básicas de identidad (incluida la residencia en Massachusetts) y de relación.  760 CMR 67.03(3).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ka da virifikasons bázikus di identidadi (ki ta inklui rizidênsia na Massachusetts) & rilasionamentu.  760 CMR 67.03(3).');
                }
            }
            else if  (reason.contains('You did not present as a household with children or a pregnant woman. 760 CMR 67.02(1)(a),(b).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou pa t prezante kòm yon fwaye ki gen timoun oswa yon fanm ansent. 760 CMR 67.02(1)(a),(b).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você não se apresentou como um domicílio com crianças ou uma gestante. 760 CMR 67.02(1)(a),(b).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('No se presentó como un hogar con niños o una mujer embarazada. 760 CMR 67.02(1)(a),(b).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ka aprizenta komu um membro di família ku kriansas ô un mudjer grávida. 760 CMR 67.06(1)(b).');
                }
            }
            if (reason.contains('Your income is above the maximum income limit. 760 CMR 67.02(5)(c).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Revni w depase limit maksimòm revni an. 760 CMR 67.02(5)(c).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Sua renda está acima do limite máximo de renda. 760 CMR 67.02(5)(c).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Sus ingresos superan el límite máximo de ingresos. 760 CMR 67.02(5)(c).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu rendimentu é supirior ao limiti masimu di rendimentu. 760 CMR 67.02(5)(c).');
                }
            }
            else if  (reason.contains('No member of your household is a U.S. citizen, is a permanent resident, has an eligible immigration status, or is an individual permanently residing in the United States under color of law. 760 CMR 67.02(7).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Okenn manm nan kay ou pa yon sitwayen ameriken, pa yon rezidan pèmanan, pa gen yon estati imigrasyon ki elijib, oswa pa yon rezidan pèmanan Ozetazini anba kouvèti lalwa. 760 CMR 67.02(7).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Nenhum membro de seu domicílio é cidadão dos EUA, residente permanente, tem status de imigração elegível ou é um indivíduo que reside permanentemente nos Estados Unidos de acordo com a lei. 760 CMR 67.02(7).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Ningún miembro de su hogar es ciudadano estadounidense, residente permanente, tiene un estatus migratorio elegible o es una persona que reside permanentemente en los Estados Unidos bajo apariencia de legalidad. 760 CMR 67.02(7).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Ninhun menbru di bu menbru di familia é un sidadon di EUA, é un rizidenti pirmanenti, ten un statutu di imigrason iligível, ô é un indivíduo ki rizidi pirmanentimenti na Stadus Unidus sob kor di lei. 760 CMR 67.02(7).');
                }
            }
            else if  (reason.contains('Alternative feasible housing is available to you. 760 CMR 67.06(1)(b).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Lòt lojman ki posib disponib pou ou. 760 CMR 67.06(1)(b).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você tem uma alternativa viável de moradia disponível. 760 CMR 67.06(1)(b).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Disponibilidad para usted de una vivienda alternativa viable. 760 CMR 67.06(1)(b).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Izisti un alternativa viável di abitason dispunível pa bó. 760 CMR 67.06(1)(b).');
                }
            }
            else if  (reason.contains('An adult household member refused employment without good cause. 760 CMR 67.02(2).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Gen yon moun nan kay la ki te granmoun ki te refize travay san rezon. 760 CMR 67.02(2).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Um membro adulto do domicílio recusou emprego sem justa causa. 760 CMR 67.02(2).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Un miembro adulto del hogar rechazó un empleo sin una buena causa. 760 CMR 67.02(2).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Un menbru adultu di menbru di familia rikuza inpregu sen justa kauza. 760 CMR 67.02(2).');
                }
            }
            else if  (reason.contains('An adult household member terminated employment or reduced hour/s of employment within the past 90 days without good cause. 760 CMR 67.02(3).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Yon manm adilt nan fwaye te mete fen nan travay oswa redui èdtan/yo nan travay nan 90 jou ki sot pase yo san rezon valab. 760 CMR 67.02(3).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Um membro adulto do domicílio saiu do emprego ou reduziu as horas de trabalho nos últimos 90 dias sem justa causa. 760 CMR 67.02(3).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Un miembro adulto del hogar finalizó su empleo o redujo sus horas de trabajo en los últimos 90 días sin una buena causa. 760 CMR 67.02(3).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Un menbru adultu di menbru di familia tirmina inpregu ô riduzi oras di inpregu na últimus 90 dias sen justa kauza. 760 CMR 67.02(3).');
                }
            }
            else if  (reason.contains('Your household’s assets exceed in value the household asset limit. 760 CMR 67.02(6)(a).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Byen fwaye w yo depase limit byen fwaye. 760 CMR 67.02(6)(a).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('O valor dos bens do seu domicílio excede o limite de bens para o domicílio. 760 CMR 67.02(6)(a).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Los activos de su hogar exceden en valor el límite de activos del hogar. 760 CMR 67.02(6)(a).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bens di bu menbru di familia ta ixsidi na valor limiti di bens di menbru di familia. 760 CMR 67.02(6)(a).');
                }
            }
            else if  (reason.contains('You transferred assets within the past year to become eligible. 760 CMR 67.02(8).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou te transfere byen nan ane ki sot pase a pou vin elijib. 760 CMR 67.02(8).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você transferiu ativos no último ano para se tornar elegível. 760 CMR 67.02(8).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Usted transfirió activos durante el último año para ser elegible. 760 CMR 67.02(8).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu transfiri bens na anu pasadu pa torna iligível. 760 CMR 67.02(8).');
                }
            }
            else if  (reason.contains('A member of your household has an outstanding warrant. 760 CMR 67.02(11).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Yon manm nan kay ou gen yon manda ki pa egzekite. 760 CMR 67.02(11).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Um membro do seu domicílio tem um mandado em aberto. 760 CMR 67.02(11).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Un miembro de su hogar tiene una orden de arresto pendiente. 760 CMR 67.02(11).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Un menbru di bu menbru di familia ten un mandadu pendenti. 760 CMR 67.02(11).');
                }
            }
            else if  (reason.contains('You received Emergency Assistance benefits, completed a 12 month HomeBASE rental assistance term, or refused an EA placement within the past 12 months. 760 CMR 67.06(1)(d).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou te resevwa avantaj Asistans Ijans, ou te ranpli yon peryòd 12 mwa asistans pou lokasyon HomeBASE, oswa ou te refize yon plasman EA nan 12 mwa ki sot pase yo. 760 CMR 67.06(1)(d).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você recebeu benefícios de Assistência Emergencial, concluiu um período de assistência para aluguel de 12 meses do HomeBASE ou recusou uma colocação de EA nos últimos 12 meses. 760 CMR 67.06(1)(d).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Recibió beneficios de Asistencia de Emergencia, completó un período de asistencia de alquiler de HomeBASE de 12 meses o rechazó una colocación de EA en los últimos 12 meses. 760 CMR 67.06(1)(d).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu ta resebi binifísius di Asistênsia di Imergênsia, kompleta un termu di asistênsia di renda HomeBASE di 12 mézis ô rikuza un puzisionamentu di EA na últimus 12 mézis. 760 CMR 67.06(1)(d).');
                }
            }
            else if  (reason.contains('You were terminated from the HomeBASE program for cause within the past 12 months. 760 CMR 65.03(4)(a).')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou te sispann nan pwogram HomeBASE pou yon rezon valab nan 12 mwa ki sot pase yo. 760 CMR 65.03(4)(a).');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você foi desligado do programa HomeBASE por justa causa nos últimos 12 meses. 760 CMR 65.03(4)(a).');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Le dieron de baja del programa HomeBASE por un motivo justificado dentro de los últimos 12 meses. 760 CMR 65.03(4)(a).');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu foi tradu di programa HomeBASE pa justa kauza na últimus 12 mézis. 760 CMR 65.03(4)(a).');
                }
            }
            
            else if  (reason.contains('You are attempting to apply from a location inconsistent with Massachusetts residency.')) {
                if (language == 'ht') {
                    translatedDenialReasons.add('Ou ap eseye aplike nan yon kote ki pa konfòm avèk rezidans Massachusetts.');
                } else if (language == 'pt_PT') {
                    translatedDenialReasons.add('Você está tentando se candidatar de um local inconsistente com a residência em Massachusetts.');
                } else if (language == 'es') {
                    translatedDenialReasons.add('Está intentando presentar la solicitud desde una ubicación que no coincide con la residencia en Massachusetts.');
                } else if (language == 'pt_BR') {
                    translatedDenialReasons.add('Bu sta tenta kandidata a partir di un lokal inkonsistenti ku rizidênsia na Massachusetts.');
                }
            }
            
            else if  (reason.contains('You became homeless to make yourself eligible for EA. 760 CMR 67.06(2)(a).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri pou fè tèt ou elijib pou EA. 760 CMR 67.06(2)(a).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia para se tornar elegível para EA. 760 CMR 67.06(2)(a).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Usted se quedó sin hogar para ser elegible para EA. 760 CMR 67.06(2)(a).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen abrigo pa ser iligível pa EA. 760 CMR 67.06(2)(a).');
                }
            }
            
            else if  (reason.contains('You became homeless to obtain a housing subsidy. 760 CMR 67.06(2)(b).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri pou w jwenn yon sibvansyon lojman. 760 CMR 67.06(2)(b).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia para obter um subsídio de moradia. 760 CMR 67.06(2)(b).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Usted se quedó sin hogar para obtener un subsidio de vivienda. 760 CMR 67.06(2)(b).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen abrigo pa ten un subsídiu di abitason. 760 CMR 67.06(2)(b).');
                }
            }
            
            if (reason.contains('You became homeless because you abandoned public or subsidized housing within the past year without good cause. 760 CMR 67.06(2)(c)')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri paske ou te abandone lojman piblik oswa sibvansyone nan dènye ane a san rezon valab. 760 CMR 67.06(2)(c).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia porque abandonou uma habitação pública ou subsidiada no último ano sem justa causa. 760 CMR 67.06(2)(c).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Se quedó sin hogar porque abandonó una vivienda pública o subsidiada durante el último año sin una buena causa. 760 CMR 67.06(2)(c).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu ta ser sen abrigo pamodi bu abandona abitason públiku ô subsídiadu na anu ki passa sen un bom justa kauza. 760 CMR 67.06(2)(c).');
                }
            }
            
            else if  (reason.contains('You became homeless because you were evicted from public or subsidized housing within the past three years for nonpayment of rent or fraud. 760 CMR 67.06(2)(c).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri paske yo te ekspilse w nan lojman piblik oswa sibvansyone nan twa dènye ane yo paske ou pa peye lwaye oswa fwod. 760 CMR 67.06(2)(c).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia porque foi despejado de uma habitação pública ou subsidiada nos últimos três anos por falta de pagamento de aluguel ou fraude. 760 CMR 67.06(2)(c).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Se quedó sin hogar porque lo(a) desalojaron de una vivienda pública o subsidiada dentro de los últimos tres años por falta de pago del alquiler o fraude. 760 CMR 67.06(2)(c).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen abrigo pamodi bu tradu di un abitason públiku ô subsídiadu na últimus três anus pa falta di pagamentu di renda ô fraudi. 760 CMR 67.06(2)(c).');
                }
            }
            
            else if  (reason.contains('You became homeless because you were evicted from private, public, or subsidized housing for criminal activity or destruction of property. 760 CMR 67.06(2)(d),(e).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri paske yo te ekspilse w nan lojman prive, piblik, oswa sibvansyone pou aktivite kriminèl oswa destriksyon pwopriyete. 760 CMR 67.06(2)(d),(e).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia porque foi despejado de uma habitação privada, pública ou subsidiada por atividade criminosa ou destruição de propriedade. 760 CMR 67.06(2)(d),(e).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Usted se quedó sin hogar porque fue desalojado de una vivienda privada, pública o subsidiada por actividad delictiva o destrucción de propiedad. 760 CMR 67.06(2)(d),(e).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen abrigo pamodi bu tradu di un abitason privadu, públiku ô subsídiadu pamodi atividadi kriminozu ô distruison di propriedadi. 760 CMR 67.06(2)(d),(e).');
                }
            }
            
            else if  (reason.contains('You became homeless because you did not cooperate with an EA or non-EA Housing Assistance Program, including a non-EA shelter. 760 CMR 67.06(2)(g).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri paske ou pa t kolabore ak yon Pwogram Asistans Lojman EA oswa ki pa EEA, tankou chèltè ki pa EEA. 760 CMR 67.06(2)(g).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia porque não cooperou com um Programa de Assistência Habitacional do EA ou que não seja do EA, incluindo um abrigo que não seja do EA. 760 CMR 67.06(2)(g).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Se quedó sin hogar porque no cooperó con un programa de asistencia de vivienda de EA o no de EA, incluido un refugio que no es de EA. 760 CMR 67.06(2)(g).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen abrigo pamodi bu ka kulabora ku un Programa di Asistênsia Abitasional di EA ô otu ki ka é ka di EA, ki ta inklui un abrigo ki ka é di EA. 760 CMR 67.06(2)(g).');
                }
            }
            
            else if  (reason.contains('You became homeless because you were asked to leave three Teen Living Programs, or you refused to accept placement in a Teen Living Program. 760 CMR 67.06(2)(h).')) {
                if (language == 'ht') {
                    translatedHomelessReasons.add('Ou te vin sanzabri paske yo te mande w kite twa Pwogram Lavi Adolesan, oswa ou te refize aksepte plasman nan yon Pwogram Lavi Adolesan. 760 CMR 67.06(2)(h).');
                } else if (language == 'pt_PT') {
                    translatedHomelessReasons.add('Você ficou sem moradia porque foi solicitado a deixar três programas de moradia para adolescentes ou se recusou a aceitar uma colocação em um programa de moradia para adolescentes. 760 CMR 67.06(2)(h).');
                } else if (language == 'es') {
                    translatedHomelessReasons.add('Se quedó sin hogar porque le pidieron que abandonara tres programas de vivienda para adolescentes o se negó a aceptar ser ubicado en un programa de vivienda para adolescentes. 760 CMR 67.06(2)(h).');
                } else if (language == 'pt_BR') {
                    translatedHomelessReasons.add('Bu fika sen sen abrigo pamodi bu pididu pa bu sai di três Programas di Vida pa Adolésentis ô pamodi bu nega aseita puzisionamentu na un Programa di Vida pa Adolésentis. 760 CMR 67.06(2)(h).');
                }
             }
            }
        }
        finalTranslatedHomelessReasons = translatedHomelessReasons;
        if(translatedHomelessReasons.size()>0){
			reasonForHomeslessPresent = true;
        }
        return translatedDenialReasons;
    }   
    //Reason For Termination 
    public List<String> getTerminationReasonTranslations() {
        List<String> separateTerminationReasons = terminationReason.split(';');
        List<String> translatedReasons = new List<String>();
        
        for (String reason : separateTerminationReasons) {
            if(language == 'en_US'){
                translatedReasons.add(reason);
            }
            else{
            if (reason.contains('Rejecting one offer of safe, permanent housing without good cause. 760 CMR 67.06(6)(a)2.')) {
                if (language == 'es') {
                    translatedReasons.add('Rechazar una oferta de vivienda segura y permanente sin una buena causa. 760 CMR 67.06(6)(a)2');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Rejeição de uma oferta de moradia segura e permanente sem justa causa. 760 CMR 67.06(6)(a)2');
                } else if (language == 'ht') {
                    translatedReasons.add('Rejte yon òf lojman ki an sekirite, pèmanan san rezon valab. 760 CMR 67.06(6)(a).');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Nega un oferta di kaza siguru i permanenti sen justa kauza. 760 CMR 67.06(6)(a)2.');
                }
            }
            else if  (reason.contains('Failure to appear at placement or refusal of placement without good cause. 760 CMR 67.06(6)(a)4.')) {
                if (language == 'es') {
                    translatedReasons.add('No presentarse a la colocación o rechazo a la ubicación sin una buena causa. 760 CMR 67.06(6)(a)4.');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Não comparecimento à colocação ou recusa de colocação sem justa causa. 760 CMR 67.06(6)(a)4.');
                } else if (language == 'ht') {
                    translatedReasons.add('Ou pa prezante nan plasman oswa refize plasman an rezon valab. 760 CMR 67.06(6)(a).');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Falta di parsi undi ki podu ô nega podu na el sen justa kauza. 760 CMR 67.06(6)(a)4.');
                }
            }
            else if  (reason.contains('Abandonment of a shelter placement without good cause. 760 CMR 67.06(6)(a)5.')) {
                if (language == 'es') {
                    translatedReasons.add('Abandono de un alojamiento sin una buena causa. 760 CMR 67.06(6)(a)5.');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Abandono da colocação em um abrigo sem justa causa. 760 CMR 67.06(6)(a)5.');
                } else if (language == 'ht') {
                    translatedReasons.add('Abandon yon plasman chèltè san rezon valab. 760 CMR 67.06(6)(a)5.');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Abandonu di puzisionamentu na abrigo sen justa kauza. 760 CMR 67.06(6)(a)5.');
                }
            }
            else if  (reason.contains('Feasible alternative housing became available. 760 CMR 67.06(6)(a)6.')) {
                if (language == 'es') {
                    translatedReasons.add('Se dispuso de viviendas alternativas viables. 760 CMR 67.06(6)(a)6.');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Uma alternativa viável de moradia ficou disponível. 760 CMR 67.06(6)(a)6.');
                } else if (language == 'ht') {
                    translatedReasons.add('Lojman altènatif ki posib te vin disponib. 760 CMR 67.06(6)(a)6.');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Abitason alternativu viável dispúnivel. 760 CMR 67.06(6)(a)6.');
                }
            }
            else if  (reason.contains('Household is no longer categorically or financially eligible. 760 CMR 67.06(6)(a)7.')) {
                if (language == 'es') {
                    translatedReasons.add('El hogar ya no es elegible categórica o financieramente. 760 CMR 67.06(6)(a)7.');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('O domicílio não é mais elegível categórica ou financeiramente. 760 CMR 67.06(6)(a)7.');
                } else if (language == 'ht') {
                    translatedReasons.add('Kay la pa kalifye kategorikman oswa finansyèman ankò. 760 CMR 67.06(6)(a)7.');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Menbru di familia dja ka é iligível en termus di katiguria ô finanserus. 760 CMR 67.06(6)(a)7.');
                }
            }
            else if  (reason.contains('An adult member of the household committed fraud on the EA program. 760 CMR 67.06(6)(a)8.')) {
                if (language == 'es') {
                    translatedReasons.add('Un miembro adulto del hogar cometió fraude en el programa EA. 760 CMR 67.06(6)(a)8.');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Um membro adulto do domicílio cometeu fraude no programa EA. 760 CMR 67.06(6)(a)8.');
                } else if (language == 'ht') {
                    translatedReasons.add('Yon manm adilt fwaye a te komèt fwod nan pwogram EA a. 760 CMR 67.06(6)(a)8.');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Un menbru adultu di familia kumiti fraudi na programa EA. 760 CMR 67.06(6)(a)8.');
                }
            }
            else if  (reason.contains('You failed to comply with your savings obligations during the six month extension period. 760 CMR 67.02(5)(e).')) {
                if (language == 'es') {
                    translatedReasons.add('No cumplió con sus obligaciones de ahorro durante el período de extensión de seis meses. 760 CMR 67.02(5)(e).');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Você não cumpriu com suas obrigações de poupança durante o período de prorrogação de seis meses. 760 CMR 67.02(5)(e).');
                } else if (language == 'ht') {
                    translatedReasons.add('Ou pa t respekte obligasyon ekonomi w yo pandan peryòd ekstansyon sis mwa a. 760 CMR 67.02(5)(e).');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Bu ka kupri bus obrigasons di poupansa duranti piríodu di istenson di seis mézis. 760 CMR 67.02(5)(e).');
                }
            }
            
            else if(reason.contains('Other reason and policy citation:')) {
                if (language == 'es') {
                    translatedReasons.add('Otro motivo y cita de la política:');
                } else if (language == 'pt_PT') {
                    translatedReasons.add('Outro motivo e citação de políticas:');
                } else if (language == 'ht') {
                    translatedReasons.add('Lòt rezon ak sitasyon politik:');
                } else if (language == 'pt_BR') {
                    translatedReasons.add('Otu motivu i sitason di polítika:');
                }
            }
        }
        }
        return translatedReasons;
    }
    
    
}