#include "core/test_support.hpp"
#include "asm_info.hpp"
#include "asm_program.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
using namespace zero;

namespace {
std::string slurp(const std::filesystem::path& path) {
  std::ifstream file(path,std::ios::binary);
  return {std::istreambuf_iterator<char>(file),{}};
}
void cases() {
  const std::string text="// a comment {A@1}\nL0:\n(W)     add (1|M0)  r4.2<1>:ud  r4.2<0;1,0>:ud  0x40:ud {I@2} // mark\n"
      "(W&~f0.1) jmpi  L0\n        math.exp (8|M0) r8.0<1>:f r9.0<1;1,0>:f {$3}\n"
      "(W)     send.ugm (1|M0) r20 r2 null:0 a0.0 0x0240E580 {ExBSO,A@1,$0}\n        sync.allwr null\n"
      "        cmp (8|M0) (ge)f1.0 null<1>:d r8.0<1;1,0>:d 4:w {$0.dst,F@3}\n"
      "        dpas.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf {Atomic}\n(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n";
  const auto p=test_value(parse_asm(text));
  test_require(p.code.size()==8 && p.labels.at("L0")==0 && p.code[0].labelled && !p.code[1].labelled,"instructions and labels");
  const auto& add=p.code[0];
  test_require(add.line==3 && add.opcode=="add" && add.predicate=="W" && add.predicate_flag.empty() && add.lanes==1 &&
      add.operands.size()==3 && add.wait.unit=='I' && add.wait.distance==2,"an add");
  test_require(p.code[1].predicate=="W&~f0.1" && p.code[1].predicate_flag=="f0.1" && p.code[1].lanes==0 &&
      p.code[1].operands.size()==1,"a predicated jump");
  test_require(p.code[2].base=="math" && p.code[2].opcode=="math.exp" && p.code[2].token==3u,"a token");
  test_require(p.code[3].operands.size()==5 && p.code[3].token==0u && p.code[3].has_tag("ExBSO") && p.code[3].wait.unit=='A',"a send");
  test_require(p.code[4].lanes==0 && p.code[4].opcode=="sync.allwr","a sync");
  test_require(p.code[5].flag=="f1.0" && p.code[5].result_waits==std::vector<uint32_t>{0} && p.code[5].wait.unit=='F',
      "a condition and a token wait");
  test_require(p.code[6].has_tag("Atomic") && !p.code[6].token && p.code[7].has_tag("EOT"),"dpas and the end");
  test_require(p.lines.size()==10 && p.lines[1]=="L0:" && p.label_lines==std::vector<size_t>{2},"the source lines");
  const auto s=test_value(parse_asm("        sync.allrd ($0,$2)\n        sync.allwr ($5) {A@1}\n        sync.allrd\n"
      "        sync.allwr null\n"));
  test_require(s.code[0].source_waits==std::vector<uint32_t>{0,2} && s.code[0].result_waits.empty(),"the listed sources");
  test_require(s.code[1].result_waits==std::vector<uint32_t>{5} && s.code[1].wait.unit=='A',"the listed results");
  test_require(s.code[2].source_waits.size()==32 && s.code[3].result_waits.size()==32,"no list means every token");
  test_require(!parse_asm("sync.allrd ($32)") && !parse_asm("sync.allrd (x)"),"a broken list is an error");
}
void marks() {
  const auto p=test_value(parse_asm("        add (8|M0) r1.0<1>:f r2.0<1;1,0>:f 1.0:f // check-ok(pairs): thread >> 1\n"
      "// check-ok(tokens): x\n"));
  test_require(p.marks.size()==2 && p.marks[0].line==1 && p.marks[0].rule=="pairs" && p.marks[0].reason=="thread >> 1" &&
      p.marks[1].line==2,"marks");
  test_require(!parse_asm("nop // check-ok(pairs):\n"),"a mark without a reason is an error");
  test_require(!parse_asm("nop // check-ok pairs\n"),"a mark without a rule is an error");
}
void errors() {
  for (const std::string_view bad:{"add (8|M0 r1.0<1>:f r2.0<1;1,0>:f 1.0:f","add r1.0<1>:f r2.0<1;1,0>:f 1.0:f",
      "nop {A@1","nop {Unheard}","(W add (1|M0) r1.0<1>:ud 1:ud","add (8|M0) r1.0<1>:f ??? 1.0:f",".declare x","/* x */",
      "add (x|M0) r1.0<1>:f r2.0<1;1,0>:f 1.0:f"})
    test_require(!parse_asm(bad),bad);
  const auto line=parse_asm("nop\nwhat is this\n");
  test_require(!line && line.error().message.starts_with("line 2:"),"the error names its line");
}
// Two words with the space between them lost: `ocloc asm` rejects each of these, so none may be read as something else.
void glued() {
  for (const std::string_view bad:{
      "mul (8|M0) r15.0<1>:fr49.0<1;1,0>:f r34.0<1;1,0>:f",            // two registers, the first with its type
      "mov (8|M0) r1.0<1>:ud 0x1:udr5.0",                              // behind an immediate's type
      "add (8|M0) r1.0<1>:f r2.0<1;1,0>:f 0.0:f0.5:f",                 // two immediates
      "add (8|M0) r1.0<1>:f r2.0<1;1,0>:f 1.0:f-0.5:f",
      "(W) send.ugm (1|M0) r20 r2 null:0 0x00x02100500",              // the two descriptors
      "(W) send.ugm (1|M0) r20 r2 null:0 a0.00x02100500",
      "(W) send.slm (8|M0) nullr10 r12:1 0x0 0x02000504",             // `null r10`: a label's name, on a send
      "(W) send.slm (8|M0) null r10 r12:10x0 0x02000504",
      "cmp (8|M0) (ge)f0.0r20.0<1>:f r1.0<1;1,0>:f 0.0:f",            // behind a condition's flag
      "mov (8|M0) r1.0<1;1,0r2.0<1>:f r3.0<1;1,0>:f",                 // inside a region
      "mov (8|M0) r1.0<1>: r2.0<1;1,0>:f",
      "mov (8|M0) r1.0<>:f r2.0<1;1,0>:f",
      "sync.nopnull",
      "(W) jmpi LNowhere",                                            // a label no line has
      "L:\ngoto (8|M0) LL L"})
    test_require(!parse_asm(bad),bad);
  const auto named=parse_asm("nop\nmul (8|M0) r15.0<1>:fr49.0<1;1,0>:f r34.0<1;1,0>:f\n");
  test_require(!named && named.error().message.starts_with("line 2:"),"the glued line is named");
  const auto lost=parse_asm("nop\n(W) jmpi LNowhere\n");
  test_require(!lost && lost.error().message.starts_with("line 2:"),"and the jump nowhere");
  for (const std::string_view fine:{
      "L0:\n(W&f0.0) jmpi L0","L0:\n(f0.0) goto.b (8|M0) L0 L0","sync.host null","sync.bar null",
      "(W) send.ugm (8|M0) r20 r2 r40:1 a0.0 0x0240E580 {ExBSO}","mov (8|M0) r1.0<1>:f r2.0<0;8,1>:hf",
      "add (8|M0) r1.0<1>:f r2.0<1;1,0>:f -1.52588e-05:f","mov (8|M0) r1.0<1>:ud qnan(0x3FFFFF):f",
      "mov (8|M0) r1.0<1>:f -inf:f","mov (8|M0) r1.0<1>:d 0x76543210:v","cmp (8|M0) (ov)f1.1 null<1>:d r1.0<1;1,0>:d 0:w",
      "dpas.8x8 (8|M0) r16.0:f null:f r32.0:u4 r40.0:s2","mov (8|M0) r1.0<1>:df r2.0<1;1,0>:hf8"})
    test_require(!!parse_asm(fine),fine);
}
void info() {
  const std::string yaml="---\nkernels:\n  - name:            a\n    user_attributes:\n      reqd_work_group_size: [ 256, 1, 1 ]\n"
      "    execution_env:\n      simd_size:       8\n      require_disable_eufusion: true\n      barrier_count:   2\n"
      "    per_thread_payload_arguments:\n"
      "      - arg_type:        local_id\n  - name:            b\n    user_attributes:\n      reqd_work_group_size:\n        - 8\n"
      "        - 2\n        - 1\n    execution_env:\n      simd_size:       16\n  - name:            c\n    execution_env:\n"
      "      simd_size:       32\n";
  const auto a=test_value(parse_ze_info(yaml,"a"));
  test_require(a.simd==8 && a.group && (*a.group)[0]==256 && a.eufusion_off && a.local_ids && a.barriers==2,"the first kernel");
  const auto b=test_value(parse_ze_info(yaml,"b"));
  test_require(b.simd==16 && b.group && (*b.group)[0]==8 && (*b.group)[1]==2 && !b.eufusion_off && !b.local_ids,"a list of sizes");
  const auto c=test_value(parse_ze_info(yaml,"c"));
  test_require(c.simd==32 && !c.group,"the host picks the group");
  test_require(!parse_ze_info(yaml,"d"),"no such kernel");
  test_require(!parse_ze_info("kernels:\n  - name: a\n","a"),"no simd_size is an error");
  test_require(!parse_ze_info("kernels:\n  - name: a\n    execution_env:\n      simd_size: x\n","a"),"a number that is none");
  // An argument that lost its `- arg_type:` line overwrites the one before it, and the kernel writes nothing.
  const std::string head="kernels:\n  - name: a\n    execution_env:\n      simd_size: 8\n    payload_arguments:\n";
  const std::string first="      - arg_type:        arg_bypointer\n        offset:          24\n        size:            8\n";
  const std::string rest="        offset:          32\n        size:            8\n";
  test_require(!!parse_ze_info(head+first+"      - arg_type:        arg_bypointer\n"+rest,"a"),"two arguments");
  const auto merged=parse_ze_info(head+first+rest,"a");
  test_require(!merged && merged.error().message.find("- arg_type:")!=std::string::npos,"an argument without its first line");
  test_require(!parse_ze_info(head+rest,"a"),"the first argument without its first line");
  // Local memory the host sizes when it launches: there is no slm_size to declare.
  const auto passed=test_value(parse_ze_info(head+first+"        addrmode:        slm\n","a"));
  test_require(passed.slm_argument && !test_value(parse_ze_info(head+first,"a")).slm_argument,"a local argument");
  // The bytes of the inline data that hold a 64-bit pointer: not a value, a pointer as a surface offset, or one behind it.
  const std::string inlined="kernels:\n  - name: a\n    execution_env:\n      simd_size: 8\n      inline_data_payload_size: 32\n"
      "    payload_arguments:\n";
  const auto argument=[](std::string_view type, int offset, int size) {
    return "      - arg_type:        "+std::string(type)+"\n        offset:          "+std::to_string(offset)+
        "\n        size:            "+std::to_string(size)+"\n";
  };
  const std::string arguments=argument("arg_bypointer",8,8)+argument("arg_byvalue",16,8)+argument("arg_bypointer",28,4)+
      argument("arg_bypointer",32,8);
  test_require(test_value(parse_ze_info(inlined+arguments,"a")).inline_pointers==0x0000FF00,"a pointer in the inline data");
  test_require(!test_value(parse_ze_info(head+arguments,"a")).inline_pointers,"no inline data");
}
// Every kernel file under the folders given parses, with the .ze_info beside it.
void files(int argc, char** argv) {
  size_t count=0, failed=0;
  for (int i=1;i<argc;++i) {
    std::error_code error;
    std::filesystem::recursive_directory_iterator at(argv[i],error), end;
    test_require(!error,"a folder of kernels");
    for (;at!=end;at.increment(error)) {
      test_require(!error,"reading a folder");
      const auto name=at->path().filename().string();
      if (!name.starts_with(".text.") || !name.ends_with(".asm")) continue;
      ++count;
      const std::string text=slurp(at->path()), yaml=slurp(at->path().parent_path()/".ze_info");
      const auto program=parse_asm(text);
      const auto kernel=parse_ze_info(yaml,name.substr(6,name.size()-10));
      if (!program) std::cerr<<at->path().string()<<": "<<program.error().message<<'\n';
      if (!kernel) std::cerr<<at->path().string()<<": "<<kernel.error().message<<'\n';
      failed+=!program || !kernel;
    }
  }
  std::cout<<count<<" kernel files, "<<failed<<" not understood\n";
  test_require(count && !failed,"every kernel file parses");
}
}

int main(int argc, char** argv) {
  if (argc>1) { files(argc,argv); return 0; }
  cases();
  marks();
  errors();
  glued();
  info();
  return 0;
}
