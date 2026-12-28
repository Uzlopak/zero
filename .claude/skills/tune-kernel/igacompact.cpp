// Probe tool: assembles a kernel's .text with libiga64, with or without automatic compaction, and writes the raw code.
// `ocloc asm` never compacts and names no line when a {Compacted} tag cannot be kept (SKILL.md, section 3).
//   g++ -std=gnu++23 -fno-exceptions -I$HOME/workspace/intel-graphics-compiler/visa/iga/IGALibrary/api \
//     .claude/skills/tune-kernel/igacompact.cpp /usr/local/lib/libiga64.so.2 -o build/igacompact
//   build/igacompact IN.asm OUT.bin compact|plain [KEEP]
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
#include "iga.h"

int main(int argc, char** argv) {
    if (argc != 4 && argc != 5) { std::fprintf(stderr, "usage: igacompact IN.asm OUT.bin compact|plain [KEEP]\n"); return 2; }
    const int keep = argc == 5 ? std::atoi(argv[4]) : 16;
    int instructions = 0;
    std::ifstream in(argv[1], std::ios::binary);
    if (!in) { std::fprintf(stderr, "cannot read %s\n", argv[1]); return 1; }
    std::string text;
    std::string line;
    // The first KEEP instructions (16 if not given) stay uncompacted: the relocations of .rel.text point into them by byte offset.
    while (std::getline(in, line)) {
        const std::size_t first = line.find_first_not_of(" \t");
        const std::size_t slash = std::min(line.find("//"), line.size());
        const bool instruction = first != std::string::npos && first < slash && line.find('(') < slash;
        // A line already tagged {Compacted} keeps its size either way.
        if (instruction && instructions++ < keep && std::strcmp(argv[3], "compact") == 0 && line.find("Compacted") == std::string::npos) {
            const std::size_t brace = line.find('{');
            if (brace < slash) line.insert(brace + 1, "NoCompact,");
            else line.insert(slash, " {NoCompact}");
        }
        text += line + '\n';
    }
    iga_context_options_t context_options = IGA_CONTEXT_OPTIONS_INIT(IGA_XE_HPG);
    iga_context_t context{};
    if (iga_context_create(&context_options, &context) != IGA_SUCCESS) { std::fprintf(stderr, "no context\n"); return 1; }
    iga_assemble_options_t options = IGA_ASSEMBLE_OPTIONS_INIT();
    if (std::strcmp(argv[3], "compact") == 0) options.encoder_opts |= IGA_ENCODER_OPT_AUTO_COMPACT;
    void* output = nullptr;
    std::uint32_t size = 0;
    const iga_status_t status = iga_context_assemble(context, &options, text.c_str(), &output, &size);
    if (status != IGA_SUCCESS) {
        const iga_diagnostic_t* errors = nullptr;
        std::uint32_t count = 0;
        iga_context_get_errors(context, &errors, &count);
        for (std::uint32_t i = 0; i < count && i < 8; ++i) std::fprintf(stderr, "line %u: %s\n", errors[i].line, errors[i].message);
        return 1;
    }
    std::ofstream out(argv[2], std::ios::binary);
    out.write(static_cast<const char*>(output), size);
    std::printf("%u bytes\n", size);
    iga_context_release(context);
    return out ? 0 : 1;
}
