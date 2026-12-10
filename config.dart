// Clés de votre projet Supabase (la clé "publishable" est faite pour être
// dans l'application : la sécurité repose sur les comptes et les règles SQL).
// Elles peuvent être remplacées à la compilation via les secrets GitHub
// SUPABASE_URL / SUPABASE_ANON_KEY (facultatif).
const String _envUrl = String.fromEnvironment('SUPABASE_URL');
const String _envKey = String.fromEnvironment('SUPABASE_ANON_KEY');

final String supabaseUrl =
    _envUrl.isNotEmpty ? _envUrl : 'https://ftomahmpejsgdoeblevg.supabase.co';
final String supabaseAnonKey = _envKey.isNotEmpty
    ? _envKey
    : 'sb_publishable_LjTlFKtp3HIIeTCM-1LJPQ_GaPzGtaC';
