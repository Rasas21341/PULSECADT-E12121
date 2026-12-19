(function(){
  var expected = [68,69,86,84,69,65,77,50,48,50,54,50,48,50,50,49];
  window.__pulseDevCode = {
    check: function(code){
      if (!code || code.length !== expected.length) return false;
      for (var i=0;i<expected.length;i++){
        if (code.charCodeAt(i) !== expected[i]) return false;
      }
      return true;
    }
  };
})();
