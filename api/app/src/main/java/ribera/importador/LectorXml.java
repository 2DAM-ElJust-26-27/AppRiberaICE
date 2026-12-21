package ribera.importador;

import org.w3c.dom.Element;
import org.w3c.dom.Node;
import ribera.model.Contacte;
import ribera.model.Entitat;
import ribera.model.Horari;
import ribera.model.Referencia;

import javax.xml.parsers.DocumentBuilderFactory;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

/**
 * Llig entitats.xml i el convertix en objectes Entitat (les mateixes classes que usa l'API).
 * Les referències (forma jurídica, municipi) porten només el codi: l'importador el resoldrà.
 */
public class LectorXml {

    private LectorXml() {
    }

    public static List<Entitat> entitats(Path fitxer) throws Exception {
        Element arrel = DocumentBuilderFactory.newInstance().newDocumentBuilder()
                .parse(fitxer.toFile()).getDocumentElement();

        List<Entitat> resultat = new ArrayList<>();
        for (Element e : fills(arrel)) {
            List<Contacte> contactes = new ArrayList<>();
            for (Element c : fills(fill(e, "contactes"))) {
                contactes.add(new Contacte(text(c, "tipus"), text(c, "valor")));
            }
            List<Horari> horaris = new ArrayList<>();
            for (Element h : fills(fill(e, "horaris"))) {
                horaris.add(new Horari(text(h, "tipus"), text(h, "descripcio")));
            }
            resultat.add(new Entitat(
                    null,
                    e.getAttribute("codi"),
                    text(e, "nom"),
                    Referencia.perCodi(text(e, "forma_juridica_codi")),
                    text(e, "sector"),
                    text(e, "adreca"),
                    Referencia.perCodi(text(e, "municipi_codi")),
                    text(e, "codi_postal"),
                    contactes, horaris, null, null, null));
        }
        return resultat;
    }

    /** Text del fill <nom>. Un element absent equival a null. */
    private static String text(Element e, String nom) {
        Element f = fill(e, nom);
        return f == null ? null : f.getTextContent().trim();
    }

    private static Element fill(Element e, String nom) {
        for (Element f : fills(e)) {
            if (f.getTagName().equals(nom)) return f;
        }
        return null;
    }

    /** Fills que són elements (sense els espais i salts de línia). Un contenidor buit torna una llista buida. */
    private static List<Element> fills(Element e) {
        List<Element> resultat = new ArrayList<>();
        if (e == null) return resultat;
        for (Node n = e.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element el) resultat.add(el);
        }
        return resultat;
    }
}
