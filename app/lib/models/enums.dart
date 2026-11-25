enum ModePaiement { especes, carte }

enum StatutDemande { enAttente, acceptee, refusee }

enum StatutTrajet { publie, complet, termine }

enum TypeDocument { cin, permis }

/// Conversion enum <-> chaîne stockée dans MongoDB (ex. « EN_ATTENTE »).
extension EnumJson on Enum {
  String toJson() =>
      name.replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]}').toUpperCase();
}

T enumFromJson<T extends Enum>(List<T> values, String raw) =>
    values.firstWhere((v) => v.toJson() == raw, orElse: () => values.first);
