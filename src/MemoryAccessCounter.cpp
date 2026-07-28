#include "llvm/IR/Function.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/Module.h"
#include "llvm/IR/PassManager.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Passes/PassPlugin.h"
#include "llvm/Support/raw_ostream.h"

using namespace llvm;

namespace {

class MemoryAccessCounter : public PassInfoMixin<MemoryAccessCounter> {
public:
  PreservedAnalyses run(Module &module, ModuleAnalysisManager &) {
    unsigned totalLoads = 0;
    unsigned totalStores = 0;

    for (Function &function : module) {
      if (function.isDeclaration())
        continue;

      unsigned functionLoads = 0;
      unsigned functionStores = 0;

      for (BasicBlock &block : function) {
        for (Instruction &instruction : block) {
          if (isa<LoadInst>(instruction))
            ++functionLoads;
          else if (isa<StoreInst>(instruction))
            ++functionStores;
        }
      }

      totalLoads += functionLoads;
      totalStores += functionStores;

      errs() << "[MemoryAccessCounter] " << function.getName()
             << ": loads=" << functionLoads
             << ", stores=" << functionStores << "\n";
    }

    errs() << "[MemoryAccessCounter] module total: loads=" << totalLoads
           << ", stores=" << totalStores << "\n";

    return PreservedAnalyses::all();
  }
};

} // namespace

PassPluginLibraryInfo getMemoryAccessCounterPluginInfo() {
  return {LLVM_PLUGIN_API_VERSION, "MemoryAccessCounter", LLVM_VERSION_STRING,
          [](PassBuilder &passBuilder) {
            passBuilder.registerPipelineParsingCallback(
                [](StringRef name, ModulePassManager &modulePassManager,
                   ArrayRef<PassBuilder::PipelineElement>) {
                  if (name != "memory-access-counter")
                    return false;

                  modulePassManager.addPass(MemoryAccessCounter());
                  return true;
                });
          }};
}

extern "C" LLVM_ATTRIBUTE_WEAK PassPluginLibraryInfo llvmGetPassPluginInfo() {
  return getMemoryAccessCounterPluginInfo();
}

