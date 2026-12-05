// Minimal Structurizr DSL validator/exporter, used by c4-structurizr.sh when
// neither the Structurizr CLI nor Docker is available.
// Run with: java -cp "<lib>/*" StructurizrTool.java validate <workspace.dsl>
//           java -cp "<lib>/*" StructurizrTool.java export <workspace.dsl> <format> <outdir>
// Formats: plantuml (C4-PlantUML), mermaid, dot
import com.structurizr.Workspace;
import com.structurizr.dsl.StructurizrDslParser;
import com.structurizr.export.Diagram;
import com.structurizr.export.DiagramExporter;
import com.structurizr.export.dot.DOTExporter;
import com.structurizr.export.mermaid.MermaidDiagramExporter;
import com.structurizr.export.plantuml.C4PlantUMLExporter;
import com.structurizr.view.View;

import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class StructurizrTool {

    public static void main(String[] args) throws Exception {
        if (args.length < 2) {
            usage();
        }
        Workspace workspace = parse(new File(args[1]));

        switch (args[0]) {
            case "validate" -> {
                System.out.println("OK: " + workspace.getModel().getElements().size() + " elements, "
                        + workspace.getModel().getRelationships().size() + " relationships");
                for (View view : workspace.getViews().getViews()) {
                    System.out.println("  view " + view.getKey() + " (" + view.getClass().getSimpleName() + ")");
                }
            }
            case "export" -> {
                if (args.length < 4) {
                    usage();
                }
                DiagramExporter exporter = switch (args[2]) {
                    case "plantuml", "c4plantuml" -> new C4PlantUMLExporter();
                    case "mermaid" -> new MermaidDiagramExporter();
                    case "dot" -> new DOTExporter();
                    default -> throw new IllegalArgumentException("Unknown format: " + args[2]);
                };
                Path out = Path.of(args[3]);
                Files.createDirectories(out);
                for (Diagram diagram : exporter.export(workspace)) {
                    Path file = out.resolve(diagram.getKey() + "." + diagram.getFileExtension());
                    Files.writeString(file, diagram.getDefinition(), StandardCharsets.UTF_8);
                    System.out.println(file);
                }
            }
            default -> usage();
        }
    }

    private static Workspace parse(File dsl) {
        try {
            StructurizrDslParser parser = new StructurizrDslParser();
            parser.parse(dsl);
            return parser.getWorkspace();
        } catch (Exception e) {
            System.err.println("INVALID: " + e.getMessage());
            System.exit(1);
            return null;
        }
    }

    private static void usage() {
        System.err.println("usage: StructurizrTool validate <workspace.dsl>");
        System.err.println("       StructurizrTool export <workspace.dsl> <plantuml|mermaid|dot> <outdir>");
        System.exit(2);
    }
}
