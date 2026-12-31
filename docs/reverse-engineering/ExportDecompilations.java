import java.io.File;
import java.io.PrintWriter;

import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;

public class ExportDecompilations extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length != 1) {
            throw new IllegalArgumentException("Percorso di output richiesto");
        }
        DecompInterface decompiler = new DecompInterface();
        decompiler.openProgram(currentProgram);
        try (PrintWriter output = new PrintWriter(new File(args[0]), "UTF-8")) {
            for (Function function : currentProgram.getFunctionManager().getFunctions(true)) {
                output.printf("\n/* %s %s %s */\n", function.getEntryPoint(), function.getName(), function.getSignature());
                DecompileResults result = decompiler.decompileFunction(function, 120, monitor);
                if (result.decompileCompleted() && result.getDecompiledFunction() != null) {
                    output.println(result.getDecompiledFunction().getC());
                } else {
                    output.printf("/* DECOMPILAZIONE FALLITA: %s */\n", result.getErrorMessage());
                }
            }
        } finally {
            decompiler.dispose();
        }
    }
}
