#include "core/advanced.hpp"
#include "core/test_support.hpp"

using namespace zero;
int main() {
  AdvancedSampling a;
  test_require(!a.enabled() && a.validate() && a.dry_sequence_breakers==std::vector<std::string>{"\n",":","\"","*"},
    "neutral defaults and built-in breakers");
  test_ok(set_advanced_flag(a,"--samplers","min_p;xtc;top_k;typical_p;dry"));
  test_require(a.enabled() && a.samplers.front()=="min_p","custom order selects the advanced graph");
  test_ok(set_advanced_flag(a,"--samplers","dry,top_k,min_p,typical_p,xtc"));
  test_require(!a.enabled(),"restoring default order returns to the neutral path");
  test_ok(set_advanced_flag(a,"--dry-sequence-breaker","END"));
  test_ok(set_advanced_flag(a,"--dry-sequence-breaker","\n"));
  test_require(a.dry_sequence_breakers==std::vector<std::string>{"END","\n"},"custom sequence breakers replace defaults");
  test_ok(set_advanced_flag(a,"--dry-sequence-breaker","none"));
  test_require(a.dry_sequence_breakers.empty(),"disable breakers");
  test_ok(set_advanced_flag(a,"--dry-multiplier","0.8"));
  test_require(a.enabled(),"active DRY");
  test_ok(set_advanced_flag(a,"--dry-penalty-last-n","0"));
  test_require(!a.enabled(),"zero window disables DRY");
  test_ok(set_advanced_flag(a,"--typical","0.85"));
  test_require(a.enabled() && a.typical_p==0.85,"local typical mass");
  test_ok(set_advanced_flag(a,"--typical-p","1"));
  test_ok(set_advanced_flag(a,"--xtc-probability","0.2"));
  test_require(a.enabled() && a.xtc_probability==0.2,"XTC probability");
  test_ok(set_advanced_flag(a,"--samplers","xtc,typical"));
  test_require(a.samplers==std::vector<std::string>{"xtc","typical_p","dry","top_k","min_p"},"append omitted filters");
  test_require(!set_advanced_flag(a,"--typical","nan") && !set_advanced_flag(a,"--typical","-0.1") &&
    !set_advanced_flag(a,"--xtc-threshold","0.6") && !set_advanced_flag(a,"--xtc-probability","2") &&
    !set_advanced_flag(a,"--dry-base","0.9") && !set_advanced_flag(a,"--dry-multiplier","-1") &&
    !set_advanced_flag(a,"--dry-allowed-length","0") && !set_advanced_flag(a,"--dry-penalty-last-n","-2") &&
    !set_advanced_flag(a,"--dry-sequence-breaker","") && !set_advanced_flag(a,"--samplers","xtc,xtc") &&
    !set_advanced_flag(a,"--samplers","dry,unknown") && !set_advanced_flag(a,"--samplers","dry;") &&
    !set_advanced_flag(a,"--unrelated","1"),"reject invalid advanced sampler settings");
  test_require(a.validate().has_value(),"failed updates leave valid settings");
}
