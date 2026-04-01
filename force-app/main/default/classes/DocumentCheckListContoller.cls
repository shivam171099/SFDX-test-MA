/*
------------------------------------------------------------------------------------------------------------------------------
 
* @NAME         :   DocumentCheckListContoller
* @DESCRIPTION  :   Rejected/Missing Document Checklist Item
* @AUTHOR       :   
* @DATE         :   
* MODIFICATION LOG:
* DEVELOPER                   DATE                        DESCRIPTION
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
  Ashwini                   10/01/2024                    RejectedDocumentChecklist
  Muskan                    10/03/2024                    #3077:DocCheckListForMissingID,getTranslateMissingIdDocChecklist
------------------------------------------------------------------------------------------------------------------------------
*/

global with sharing class DocumentCheckListContoller {
    
    global String caseId{get;set;}
    // Constructor method
    global DocumentCheckListContoller(){
    } 
    global List<Case_Checklist_Item__c> DocumentCheckList{
        get{  
            List<Case_Checklist_Item__c>  checkList = new List<Case_Checklist_Item__c>();
            if(String.isNotBlank(caseId)){
                checkList=[select id,name,Status__c,Checklist_Item_Name__c,Case__c from Case_Checklist_Item__c where Status__c= 'Rejected/Missing' AND case__c=:caseId With SECURITY_ENFORCED];
            }
            return checkList;
        }set;
        
    }
    //Called from Visualforce Component:EA_DocCheckListForMissingID
    global List<String> DocCheckListForMissingID {
        get {
            List<String> checkList = new List<String>();
            if (String.isNotBlank(caseId)) {
                for (Case_Checklist_Item__c item : [
                    SELECT Id, Name, Status__c, Checklist_Item_Name__c, Case__c, EA_Sequence_Number__c 
                    FROM Case_Checklist_Item__c 
                    WHERE Status__c = 'Rejected/Missing' 
                      AND Case__c = :caseId 
                      AND (
                          Checklist_Item_Name__c LIKE '%Proof of Familial Relationship%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Identity%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Relationship%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Guardianship and/or custody%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Pregnancy%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Earned income%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Unearned income%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Reason Not Employed%' OR
                          Checklist_Item_Name__c LIKE '%Most current Bank statement%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Vehicle%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Other Assets and Financial Holdings%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Immigration Status%' OR
                          Checklist_Item_Name__c LIKE '%Social Security Number%' OR
                          Checklist_Item_Name__c LIKE '%Proof of MA Residency%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Eviction%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Condemnation%' OR
                          Checklist_Item_Name__c LIKE '%Proof of Unauthorized Guests%' OR
                          Checklist_Item_Name__c LIKE '%Address History%' OR
                          Checklist_Item_Name__c LIKE '%Domestic Violence%' OR
                          Checklist_Item_Name__c LIKE '%Other%'
                      )
                    WITH SECURITY_ENFORCED
                ]) {
                    checkList.add(item.EA_Sequence_Number__c + '. ' + item.Checklist_Item_Name__c);
                }
            }
            return checkList;
        }
        set;
    }
    //Called from Visualforce Component:EA_TranslateDocChecklistForMissingID
       public List<String> getTranslateMissingIdDocChecklist() {
        List<Case_Checklist_Item__c> checkList = new List<Case_Checklist_Item__c>();
        if (String.isNotBlank(caseId)) {
               /*Limit of 49999 added -  Added as part of review now fix:Sunitha*/
            checkList = [SELECT Id, Name, Status__c, Checklist_Item_Name__c, Case__c, Case__r.Languages__c,EA_Sequence_Number__c FROM Case_Checklist_Item__c WHERE Status__c = 'Rejected/Missing' 
                         AND Case__c = :caseId AND (Checklist_Item_Name__c LIKE '%Proof of Familial Relationship%' OR Checklist_Item_Name__c LIKE '%Proof of Identity%') 
                         WITH SECURITY_ENFORCED LIMIT 49999];
        }

        List<String> translatedCheckList = new List<String>();
        for (Case_Checklist_Item__c item : checkList) {
             if(item.Case__r.Languages__c == 'en_US'){
                translatedCheckList.add(item.EA_Sequence_Number__c + '. '+ item.Checklist_Item_Name__c);
            }
            else{
            // Checklist 1
            if (item.Checklist_Item_Name__c.contains('Proof of Identity (State Issued driver’s license, birth certificates, passport, etc. )')) {
                if (item.Case__r.Languages__c == 'ht') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Idantite pou Lisans chofè, sètifika nesans, dosye tribinal, paspò, oswa lòt dokiman nou aksepte.');
                } else if (item.Case__r.Languages__c == 'es') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de identidad para Licencia de conducir, certificado de nacimiento, registros judiciales, pasaporte u otro documento aceptado.');
                } else if (item.Case__r.Languages__c == 'pt_PT') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovante de identidade para Carteira de habilitação, certidão de nascimento, registros judiciais, passaporte ou outro documento aceito.');       
                } else if (item.Case__r.Languages__c == 'pt_BR') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di identidadi pa Karta di konduson, sertidon di nasimentu, rigistus judisial, pasaporti ô otu dokumentu aseitu).');
                }
            }
            // Checklist 2
            else if (item.Checklist_Item_Name__c.contains('Proof of Familial Relationship (Birth certificates, custody paperwork, estimated due date letter, etc)')) {
                if (item.Case__r.Languages__c == 'ht') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Relasyon pou Sètifika nesans ki montre non(yo) paran(yo), sètifika maryaj, papye divòs, papye adopsyon, oswa lòt dokiman yo aksepte.');
                } else if (item.Case__r.Languages__c == 'es') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de parentesco para Acta de nacimiento que muestre el nombre de los padres, certificado de matrimonio, documentos de divorcio, documentos de adopción, u otro documento aceptado.');
                } else if (item.Case__r.Languages__c == 'pt_PT') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de vínculo para Certidão de nascimento com o(s) nome(s) do(s) pai(s), certidão de casamento, documentos de divórcio, documentos de adoção ou outro documento aceito.');       
                } else if (item.Case__r.Languages__c == 'pt_BR') {
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Rilasionamentu pa Sertidon di nasimentu ku nomis di pais, sertidon di kazamentu, dokumentus di divórsiu, dokumentus di adoson ô otu dokumentu aseitu.');
                }
            } else {
                translatedCheckList.add(item.Checklist_Item_Name__c);
            }
        }
        }
        return translatedCheckList;
    }
    

    //Document Checklist Translation
    global List<String> RejectedDocumentChecklist {
        get{
            List<Case_Checklist_Item__c>  checkList = new List<Case_Checklist_Item__c>();
            if(String.isNotBlank(caseId)){
                checkList=[select id,name,Status__c,Checklist_Item_Name__c,Case__c,Case__r.Languages__c,EA_Sequence_Number__c from Case_Checklist_Item__c where Status__c= 'Rejected/Missing' AND case__c=:caseId With SECURITY_ENFORCED];
            }
            List<String>  translatedCheckList = new List<String>();
            
            for(Case_Checklist_Item__c item : checkList){
                 if(item.Case__r.Languages__c == 'en_US'){
                   translatedCheckList.add(item.EA_Sequence_Number__c + '. '+ item.Checklist_Item_Name__c);
                 }
                else {
                //Checklist 1
                if(item.Checklist_Item_Name__c.contains('Proof of Identity (State Issued driver’s license, birth certificates, passport, etc. )')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Idantite pou Lisans chofè, sètifika nesans, dosye tribinal, paspò, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de identidad para Licencia de conducir, certificado de nacimiento, registros judiciales, pasaporte u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovante de identidade para Carteira de habilitação, certidão de nascimento, registros judiciais, passaporte ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di identidadi pa Karta di konduson, sertidon di nasimentu, rigistus judisial, pasaporti ô otu dokumentu aseitu).');
                    }
                    
                }
                //Checklist 2
                else if(item.Checklist_Item_Name__c.contains('Proof of Familial Relationship (Birth certificates, custody paperwork, estimated due date letter, etc)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Relasyon pou Sètifika nesans ki montre non(yo) paran(yo), sètifika maryaj, papye divòs, papye adopsyon, oswa lòt dokiman yo aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de parentesco para Acta de nacimiento que muestre el nombre de los padres, certificado de matrimonio, documentos de divorcio, documentos de adopción, u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de vínculo para Certidão de nascimento com o(s) nome(s) do(s) pai(s), certidão de casamento, documentos de divórcio, documentos de adoção ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Rilasionamentu pa Sertidon di nasimentu ku nomis di pais, sertidon di kazamentu, dokumentus di divórsiu, dokumentus di adoson ô otu dokumentu aseitu.');
                    }
                    
                }
               
                //Checklist 3
                else if(item.Checklist_Item_Name__c.contains('Proof of Guardianship and/or custody (Child protection agency document or court records)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Responsablite legal ak/oswa gad pou Dokiman ajans pwoteksyon timoun oswa dosye tribinal, oswa lòt dokiman nou aksepte');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de tutela y/o custodia de Documento de la agencia de protección infantil o registros judiciales u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de tutela e/ou custódia para Documento da agência de proteção à criança, registros judiciais ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Kusódia i/ô guarda pa Dokumentu di agênsia di pruteson di menoris ô rigistus di tribunal, ô otu dokumentu aseitu.');
                    }
                }
                
                
                //Checklist 4
                else if(item.Checklist_Item_Name__c.contains('Proof of Pregnancy (letter, email, or record from a medical provider showing the pregnancy due date)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv gwosès pou Deklarasyon doktè/enfimyè ou siyen ki verifye gwosès la ak dat akouchman an.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de embarazo para Declaración firmada por su médico/enfermera partera verificando el embarazo y la fecha prevista del parto.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de gravidez para Declaração assinada por seu médico/enfermeira parteira comprovando a gravidez e a data prevista do parto.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Gravidés pa Diklarason sinadu pa bu médiku/infermera obstetra ki ta konprova gravidez i data privistu.');
                    }
                    
                }
                
                //Checklist 5
                else if(item.Checklist_Item_Name__c.contains('Proof of Earned Income (paystubs indicating gross income received in the 30 days prior to the date on this notice, statement from employer on company letterhead indicating gross income received in the 30 days prior to the date on this notice)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv revni ou touche pou Souch Peman ki endike revni brit yo te resevwa nan 30 jou anvan dat avi sa a, deklarasyon patwon an ekri sou tèt lèt konpayi an ki endike revni brit yo te resevwa nan 30 jou anvan dat avi sa a, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de ingresos del trabajo para Talones de pago que indiquen los ingresos brutos recibidos en los 30 días anteriores a la fecha de este aviso, declaración del empleador escrita en papel membretado de la empresa que indique los ingresos brutos recibidos en los 30 días anteriores a la fecha de este aviso, u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovante de renda auferida para Contracheques que demonstrem a renda bruta recebida nos 30 dias anteriores à data desta notificação, declaração do empregador escrita em papel timbrado da empresa que demonstre a renda bruta recebida nos 30 dias anteriores à data desta notificação ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di rendimentu Pagu di trabadju pa Risibus di vensimentu ta indika rendimentu brutu resebidu na 30 dias antis di data di prizenti avizu, diklarason di entidadi patronal na papel timbradu di inpreza indika rendimentu brutu resebedu na 30 dias antis di data di prizenti avizu, ô otu dokumentu aseitu.');
                    }
                    
                }
                 
                
                //Checklist 6
                else if(item.Checklist_Item_Name__c.contains('Proof of Unearned Income (Benefit award letter, payment document or check copy, statement from payment agency, pension award letters (Retirement, Survivors, RSDI), SSI, unemployment Benefits, Worker’s Compensation, Veterans Benefits, support/alimony)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv revni ki pa touche pou Lèt pou bay avantaj, kopi dokiman peman oswa chèk, deklarasyon alekri nan men ajans ki fè peman an, lèt pou bay pansyon (Retrè, Sivivan, Asirans Andikap (RSDI), SSI, Benefis Chomaj, Konpansasyon Travayè, Avantaj Veteran, sipò/pansyon alimantè), oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de ingresos no devengados para Carta de concesión de beneficios, copia del documento de pago o cheque, declaración escrita de la agencia que realiza el pago, cartas de concesión de pensión (Seguro de jubilación, para sobrevivientes e incapacidad [RSDI], SSI, beneficios por desempleo, compensación para trabajadores, beneficios para veteranos, manutención/pensión alimentaria), u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovante de renda não auferida para Carta de concessão de benefício, cópia de documento de pagamento ou cheque, declaração por escrito da agência que efetua o pagamento, cartas de concessão de pensão (aposentadoria, sobrevivência, seguro de invalidez (RSDI), SSI, subsídios de desemprego, indenização trabalhista, benefícios para veteranos, pensão alimentícia para criança/ex-cônjuge) ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Rendimentus ka Ganhadu pa Karta di atribuison di prestasons, kópia di dokumentu di pagamentu ô xeki, diklarason skritu di agênsia ki fazi pagamentu, kartas di atribuison di pensons (riforma, sobrevivênsia, siguru di invalidez (RSDI), SSI, Binifisius di dizimpregu, indiminizason di Trabadjadoris, Binifisius di Veteranus, apoiu/alimentason), ô otu dokumentu aseitu.');
                    }
                    
                }
                
                //Checklist 7
                else if(item.Checklist_Item_Name__c.contains('Proof of Reason Not Employed with last work date (Proof of income loss in past 90 days (Layoff notice, dismissal letter, unemployment registration or claim status) or Proof of inability to work due to physical / mental condition')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Rezon ki fè yo pa Anplwaye pou Prèv pèt revni nan 90 jou ki sot pase yo tankou dat kote ou te dènye travay la se rezon ki fè ou pa travay ankò. (Avi revokasyon oswa lèt revokasyon, enskripsyon chomaj aktyèl, ak prèv estati reklamasyon chomaj la.) Pou Rezon Medikal – Prèv ou pa kapab travay oswa patisipe nan yon aktivite pwogram travay akòz yon pwoblèm fizik oswa mantal ki gen ladan dat moun nan pa t kapab travay la. (Deklarasyon alekri yon founisè swen sante) Oswa lòt dokiman nou aksepte.8. Relve Bankè ki pi resan.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de razón de desempleo para Evidencia de pérdida de ingresos en los últimos 90 días, incluida la fecha en la que trabajó por última vez o el motivo por el que ya no es empleado. (Aviso de despido o carta de despido, registro de desempleo actual y comprobante del estado del reclamo por desempleo).  Prueba de que no puede trabajar o participar en una actividad del programa de trabajo debido a una condición física o mental, incluida la fecha en la que la persona no estaba en condiciones de trabajar. (Declaración escrita de un proveedor de atención médica). U otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação do motivo de não estar empregado Comprovação de perda de renda nos últimos 90 dias, incluindo a data em que trabalhou pela última vez e o motivo pelo qual não está mais empregado. (Aviso de demissão ou carta de demissão, registro de desemprego atual e comprovante de status do pedido de seguro-desemprego).  Comprovação de que está incapacitado de trabalhar ou participar de uma atividade de programa de trabalho devido a uma condição física ou mental, incluindo a data em que o indivíduo não pôde trabalhar. (Declaração por escrito de um profissional de saúde). U otro documento aceptado.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Motivu pa Ka sta Ku Trabadju Prova di perda di rendimentus na últimus 90 dias, ki ta inklui data na ki bu trabadja pa últimu vez i razon pa kual bu dexa di sta ku trabadju. (Avizu di dispidimentu ô karta di dispidimentu, rigistu di dizimpregu atual i prova di situason di pididu di subsídiu di dizimpregu).  Prova di ki bu é kapáz di trabadja ô partisipa na un atividadi di programa di trabadju pamodi un kondison fiziku ô mental, ki ta inklui data en ki indivídu ka foi pusível trabadja. (Diklarason skritu di un prestador di kuidadus di saúdi). Ô otu dokumentu aseitu.');
                    }
                    
                    
                }
                
                //Checklist 8
                else if(item.Checklist_Item_Name__c.contains('Most current Bank statement (Current bank statement from a bank or financial institution for all checking, savings, Certificate of Deposits or IRA’s)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Relve Bankè ki pi resan: Dènye relve bankè yon bank oswa yon enstitisyon finansye pou tout chèk, ekonomi, Sètifika Depo oswa IRA, oswa lòt dokiman ki aksepten.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Estado de cuenta bancario más reciente: Estado de cuenta bancario actual de un banco o institución financiera para todas las cuentas corrientes, de ahorro, certificados de depósito o IRA, u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Extrato bancário mais atual: Extrato bancário atual de um banco ou instituição financeira relativo a todas as contas corrente e poupança, certificados de depósitos ou IRAs ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Istratu Bankáriu más risenti: Istratu bankáriu atual di un banku ô instituison finanseru pa tudu kontas atual, poupansas, sertifikadus di dipózitu ô IRA, ô otu dokumentu aseitu.');
                    }
                    
                }
                
                //Checklist 9
               else if(item.Checklist_Item_Name__c.contains('Proof of Vehicle (Vehicle registration, vehicle title, written estimate of the vehicle’s fair market value from a licensed dealer)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv veyikil la: Enskripsyon veyikil, tit veyikil, estimasyon alekri sou jis valè machann veyikil la ki soti nan men yon konsesyonè ki gen lisans, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de titularidad de vehículo: Matrícula del vehículo, título del vehículo, estimación escrita del valor justo de mercado del vehículo por parte de un concesionario autorizado u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de veículo: Registro do veículo, título do veículo, estimativa por escrito do valor justo de mercado do veículo de uma concessionária licenciada ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Veíkulu: Rigistu di veíkulu, títulu di propriedadi di veíkulu, stimativa skritu di justu valor di merkadu di veíkulu fetu pa un kumersianti autorizadu ô otu dokumentu aseitu.');
                    }
                    
                    
                }
                
                //Checklist 10
                else if(item.Checklist_Item_Name__c.contains('Proof of Other Assets and Financial Holdings (Documents showing the value of the assets. (Pension, Keogh, 401k, other pension funds, property, real estate))')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Lòt Aktif ak Avwa Finansye pou Dokiman ki montre valè byen yo. (Pansyon, Keogh, 401k, lòt fon pansyon, pwopriyete, byen imobilye).');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de otros activos y participaciones financieras para Documentos que demuestran el valor de los activos. (Pensión, Keogh, 401k, otros fondos de pensión, propiedad, bienes raíces).');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de outros ativos e participações financeiras para Documentos que comprovem o valor dos ativos. (Pensão, Keogh, 401k, outros fundos de pensão, propriedade, imóveis).');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di otus ativus i partisipasons finanserus pa Dokumentus ki ta mostra valor di bens. (Penson, Keogh, 401k, otus fundus di penson, propriedadis, bens imóvel).');
                    }
                    
                    
                }
                
                
                //Checklist 11
                else if(item.Checklist_Item_Name__c.contains('Proof of Immigration Status (U.S. issued passport, green card, documentation that U.S. is aware of the person’s presence and not trying to make them leave)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Estati Moun ki Pa Sitwayen pou Kat Enskripsyon Etranje, Kat Otorizasyon Travay, Kat Rezidan Tanporè, Dosye Arive-Deparasyon, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de condición de no ciudadano(a) para Tarjeta de Residente Permanente, Tarjeta de Autorización de Empleo, Tarjeta de Residente Temporal, Registro de Entrada/Salida u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de status de não cidadão para Cartão de registro de estrangeiro, cartão de autorização de emprego, cartão de residente temporário, registro de chegada e saída ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Statutu di Nao Sidadon pa Karton di rigistu di strangeru, karton di autorizason di trabadju, karton di rizidenti tenpuráriu, rigistu di xegada i partida ô otu dokumentu aseitu');
                    }
                    
                }
               
                //Checklist 12
                else if(item.Checklist_Item_Name__c.contains('Social Security Number (Copy of Social Security Card or show proof that you have applied for a Social Security Number)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Nimewo Sekirite Sosyal: Kopi Kat Sekirite Sosyal la oswa montre prèv ke ou te aplike pou yon Nimewo Sekirite Sosyal, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Número de seguro social: Copia de la tarjeta de seguro social o mostrar prueba de que ha solicitado un número de seguro social u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Número de Seguridade Social: Cópia do cartão de Seguridade Social ou comprovação de que você solicitou um número de Seguridade Social, ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Numeru di Siguransa Sosial: Kópia di Karton di Siguransa Sosial ô prova di ki bu kandidata pa un numeru di Siguransa Sosial, ô otu dokumentu aseitu.');
                    }
                    
                    
                }
               
                
                //Checklist 13
                else if(item.Checklist_Item_Name__c.contains('Proof of MA Residency (MassHealth registration, voter or school registration, and/or any Massachusetts ID, etc. )')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Rezidans Massachusetts: ID MA valab, bòdwo sèvis piblik, bòdwo telefòn selilè, bòdwo kat kredi, bòdwo doktè, bòdwo lopital, paystubs nan men anplwayè aktyèl ki gen non ak adrès, oswa lèt lekòl orijinal, enskripsyon elektè, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de residencia en Massachusetts: Identificación válida de Massachusetts, factura de servicios públicos, factura de teléfono celular, factura de tarjeta de crédito, facturación médica, factura del hospital, recibos de pago del empleador actual que contengan nombre y dirección, o carta escolar original, registro de votante u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovante de residência em Massachusetts: Documento de identidade válido de Massachusetts, conta de serviços públicos, conta de telefone celular, fatura de cartão de crédito, conta de consultório médico, conta de hospital, contracheques do empregador atual que contenham nome e endereço, ou carta original da escola, título de eleitor ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Komprovativu di risidênsia na Massachusetts: Identifikason válidu di stadu di Massachusetts, fatura di sirvisus públikus, fatura di telemóvel, fatura di karton di kréditu, fatura di médiku, fatura di ospital, risibus di vensimentu di entidadi patronal atual ku nomi i inderesu, ô karta original di skola, rigistu di ileitor ô otu dokumentu aseitu.');
                    }
                    
                }
                
                //Checklist 14
                else if(item.Checklist_Item_Name__c.contains('Address History (Complete address history for the past 3 years indicating where the family lived, rented, stayed, or slept. Must include address, dates, primary tenant’s name, phone number, & relationship to applicant & reason no longer staying there.)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Yon istorik adrès konplè pandan twa dènye ane yo ki endike kote fanmi an te viv, lwe, rete oswa dòmi. Enfòmasyon yo dwe gen ladan adrès, dat, telefòn lokatè prensipal la, non lokatè prensipal la, relasyon ak lokatè prensipal la ak rezon ki fè ou pa ka rete la ankò.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Historial de domicilios: Un historial completo de direcciones de los últimos tres años que indique dónde ha vivido, alquilado, se ha alojado o pasado la noche la familia. La información debe incluir la dirección, fechas, teléfono del inquilino principal, nombre del inquilino principal, relación con el inquilino principal y el motivo por el que ya no puede permanecer allí.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Histórico de endereços: Um histórico completo de endereços dos últimos três anos, que demonstre onde a família morou, alugou, ficou ou dormiu. As informações devem incluir o endereço, as datas, o telefone do inquilino principal, o nome do inquilino principal, o vínculo com o inquilino principal e o motivo pelo qual você não pode mais permanecer no local.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Stóriku di Inderesus: Un istóriku kompletu di inderesus di últimus três anus, indika undi família vivi, luga, fika ô durmi. Informasons devi inklui inderesu, datas, tilifoni di inkilinu prinsipal, nomi di inkilinu prinsipal, rilason ku inkilinu prinsipal i motivu pa kual dja ka podi pirmanesi na lokal.');
                    }
                    
                    
                }
                
                //Checklist 15 
                else if(item.Checklist_Item_Name__c.contains('Proof of Condemnation (Documents from Code Enforcement indicating the apartment has been condemned,')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv kondanasyon: Dokiman ki soti nan Aplikasyon Kòd ki endike apatman an te kondane, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de la condena: Documentos de cumplimiento del código que indiquen que el apartamento ha sido inhabilitado, u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de condenação: Documentos das autoridades de aplicação da lei que demonstrem que o apartamento foi condenado ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di kondenason: Dokumentus di Sirvisu di Inspeson di Kódigu, indika ki apartamentu foi kondenadu, ô otu dokumentu aseitu.');
                    }
                  
                    
                }
                
                //Checklist 16
                else if(item.Checklist_Item_Name__c.contains('Proof of Eviction (All eviction documents including the Notice to Quit, summons to court, all judgments, all agreements, all motions, execution and 48 hour notice. Condemnation – Documents from Code Enforcement indicating the apartment has been condemned)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv ekspilsyon nan: Tout dokiman ekspilsyon tankou Avi pou Kite, asiyasyon nan tribinal, tout jijman, tout akò, tout mosyon, egzekisyon ak avi 48 èdtan, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprobante de desalojo de: Todos los documentos de desalojo, incluido el aviso de desalojo, citación judicial, todas las sentencias, todos los acuerdos, todas las mociones, ejecución y aviso de 48 horas u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de despejo em: Todos os documentos de despejo, incluindo a Notificação de Despejo, intimação judicial, todas as decisões judiciais, todos os acordos, todas as moções, execução e notificação de 48 horas ou outro documento aceito');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Dispeju na: Tudu dokumentus di dispeju, ki ta inklui avizu di disokupason, sitason en tribunal, tudu sentensas, tudu akordu, tudu mosons, izekuson i avizu antis di 48 oras, ô otu dokumentu aseitu');
                    }
                    
                    
                }
                
                //Checklist 17
               else if(item.Checklist_Item_Name__c.contains('Proof of Unauthorized Guests (Letter from the primary tenant containing the name, address, phone number and why you are unable to stay with them and a Notice to Quit issued to the primary tenant for unauthorized guests.)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prèv Envite San Otorizasyon yo: Lèt ki soti nan men lokatè prensipal la ki gen non, adrès, nimewo telefòn ak poukisa ou pa kapab rete avèk yo. Oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prueba de huéspedes no autorizados: Carta del inquilino principal que contenga el nombre, la dirección, el número de teléfono y el motivo por el cual no puede quedarse con ellos. U otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Comprovação de hóspedes não autorizados: Carta do inquilino principal com o nome, o endereço, o número de telefone e o motivo pelo qual você não pode ficar com ele. Ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Prova di Óspidis ka Autorizadu: Karta di inkilinu prinsipal ku nomi, morada, numeru di tilifoni i razon pa kual ka podi fika ku el.Ô otu dokumentu aseitu.');
                    }
                    
                }
                
                
                //Checklist 18
                else if(item.Checklist_Item_Name__c.contains('Domestic Violence (Medical documentation of injuries; Reports from licensed therapist, counselor, domestic violence professional, or clergy; Police or Court reports; restraining order; attorney letter; or entering a domestic violence victims’ shelter)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Dokiman medikal sou blesi ki gen anpil chans yo te koze pa vyolans domestik, dokiman pwofesyonèl tyès pati - tankou rapò sikolojik oswa dokiman ki soti nan men yon terapet ki gen lisans, konseye, pwofesyonèl vyolans domestik, direktè yon ajans sèvis sosyal, oswa yon manm nan klèje a ki aji nan yon rapò konsèy, rapò Tribinal, lòd restriksyon, Lèt nan ki soti men avoka ki gen ladan dokimantasyon solid sou vyolans domestik, antre nan yon chèltè espesyalize pou viktim vyolans domestik, oswa lòt dokiman nou aksepte.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Violencia doméstica: Documentación médica de lesiones que probablemente hayan sido causadas por violencia doméstica, documentación profesional de terceros, incluidos informes psicológicos o documentación de un terapeuta autorizado, consejero, profesional de violencia doméstica, director de una agencia de servicios sociales o un miembro del clero que actúe en un papel de asesoramiento, informes policiales, informes judiciales, orden de restricción, carta del abogado que incluya documentación de respaldo de violencia doméstica, ingreso a un refugio especializado para víctimas de violencia doméstica u otro documento aceptado.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Violência doméstica: Documentação médica de lesões provavelmente causadas por violência doméstica, documentação profissional de terceiros – incluindo relatórios psicológicos ou documentação de um terapeuta licenciado, conselheiro, profissional de violência doméstica, diretor de uma agência de serviços sociais ou membro do clero que atue em uma função de aconselhamento – relatórios policiais, relatórios judiciais, ordem de proteção, carta de um advogado que inclua documentação comprobatória de violência doméstica, entrada em um abrigo especializado para vítimas de violência doméstica ou outro documento aceito.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Violênsia Doméstika: Dokumentason médiku di ferimentus ki podi ter sidu kauzadu pa violênsia duméstiku, dokumentason prufisional di Terserus—ki ta inklui rilatórius psikológikus ô dokumentason di un terapeuta lisensiadu, konselheru, prufisional di violênsia duméstiku, diretor di un agênsia di sirvisus sosial ô un menbru di kleru ki atua komu konselheru —Rilatórius di polísia, rilatórius di tribunal, ordi di ristrison, karta di un advogadu ki inklua dokumentason komprovativu di violênsia duméstiku, entrada na un kaza di abrigo spesializadu pa vítimas di violênsia duméstiku, ô otus dokumentos aseite.');
                    }
                    
                }
               
                
                //Checklist 19
                else if(item.Checklist_Item_Name__c.contains('Other (HC to define during application processing)')){
                    if(item.Case__r.Languages__c == 'ht'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Lòt Dokimane.');
                    }else if(item.Case__r.Languages__c == 'es'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Otros documentos.');
                    }else if(item.Case__r.Languages__c == 'pt_PT'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Outros documentoso.');       
                    }else if(item.Case__r.Languages__c == 'pt_BR'){
                        translatedCheckList.add(item.EA_Sequence_Number__c + '. '+'Otus dokumentus.');
                    }
                    
                }
                else{
                    translatedCheckList.add(item.EA_Sequence_Number__c + '. '+item.Checklist_Item_Name__c);
                }
                
             }
            }
            return translatedCheckList;
        }set;
    }
}