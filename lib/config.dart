/// Dominio público donde se sirve (o se servirá) la versión web de EKEKO.
/// Cambia este valor cuando tengas un hosting/dominio definitivo — es el
/// único lugar que hay que tocar para que todos los enlaces compartidos
/// apunten al lugar correcto.
const String kWebBaseUrl = 'https://nayereulate.github.io/ekeko-app';

String publicBusinessUrl(String slug) => '$kWebBaseUrl/negocio/$slug';
