({
  qsToEventMap: {
    startURL: "e.c:setStartUrl"
  },

  qsToEventMap2: {
    expid: "e.c:setExpId"
  },

  handleLogin: function (component, event, helpler) {
    let username = component.find("username").get("v.value");
    let password = component.find("password").get("v.value");
    let action = component.get("c.login");

    let recaptchaResponse = component.get("v.recaptchaResponse");

    action.setParams({
      username: username,
      password: password,
      startUrl: "",
      recaptchaResponse: recaptchaResponse
    });
    action.setCallback(this, function (a) {
      document.dispatchEvent(new Event("grecaptchaReset"));

      let rtnValue = a.getReturnValue();
      if (rtnValue !== null) {
        component.set("v.errorMessage", rtnValue);
        component.set("v.showError", true);
      }
    });
    $A.enqueueAction(action);
  },

  getIsUsernamePasswordEnabled: function (component, event, helpler) {
    let action = component.get("c.getIsUsernamePasswordEnabled");
    action.setCallback(this, function (a) {
      let rtnValue = a.getReturnValue();
      if (rtnValue !== null) {
        component.set("v.isUsernamePasswordEnabled", rtnValue);
      }
    });
    $A.enqueueAction(action);
  },

  getIsSelfRegistrationEnabled: function (component, event, helpler) {
    let action = component.get("c.getIsSelfRegistrationEnabled");
    action.setCallback(this, function (a) {
      let rtnValue = a.getReturnValue();
      if (rtnValue !== null) {
        component.set("v.isSelfRegistrationEnabled", rtnValue);
      }
    });
    $A.enqueueAction(action);
  },

  getCommunityForgotPasswordUrl: function (component, event, helpler) {
    let action = component.get("c.getForgotPasswordUrl");
    action.setCallback(this, function (a) {
      let rtnValue = a.getReturnValue();
      if (rtnValue !== null) {
        component.set("v.communityForgotPasswordUrl", rtnValue);
      }
    });
    $A.enqueueAction(action);
  },

  getCommunitySelfRegisterUrl: function (component, event, helpler) {
    let action = component.get("c.getSelfRegistrationUrl");
    action.setCallback(this, function (a) {
      let rtnValue = a.getReturnValue();
      if (rtnValue !== null) {
        component.set("v.communitySelfRegisterUrl", rtnValue);
      }
    });
    $A.enqueueAction(action);
  },

  setBrandingCookie: function (component, event, helpler) {
    let expId = component.get("v.expid");
    if (expId) {
      let action = component.get("c.setExperienceId");
      action.setParams({ expId: expId });
      action.setCallback(this, function (a) {});
      $A.enqueueAction(action);
    }
  }
});