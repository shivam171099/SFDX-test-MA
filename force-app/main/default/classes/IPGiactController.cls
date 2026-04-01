global class IPGiactController implements Callable{
   
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }

    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options)
    {
        if (methodName == 'checkColorAlertMessage')
        {
            List<Object> arguments = (List<Object>)inputs.get('arguments');
            checkColorAlertMessage(arguments);
            output.put('result', checkColorAlertMessage(arguments));
        }
        return true;
    }


    public static String checkColorAlertMessage(List<Object> lstAlertMessageCode){
        List<String> redCodes = new List<String>{'108','110','120','220','300','301','320','321','322','400','420','520','521','522','523','524','531','532','533','534'};
        List<String> yellowCodes = new List<String>{'102','103','104','105','106','107','109','111','113','114','116','117','119','121','201','202','204','205','530'};
        List<String> greenCodes = new List<String>{'101','112','115','118','130','203','501','525','535'};
        String alertMessageCode = (String) String.valueOf(lstAlertMessageCode[0]);

        if(redCodes.contains(alertMessageCode)){
            return Label.GIACTRed;
        }
        else if(yellowCodes.contains(alertMessageCode)){
            return Label.GIACTYellow;
        }
        else if(greenCodes.contains(alertMessageCode)){
            return Label.GIACTGreen;
        }
        else{
            return '';
        }

        
    }
}