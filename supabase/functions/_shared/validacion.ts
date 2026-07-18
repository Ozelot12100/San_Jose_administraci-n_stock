// Validaciones de payload compartidas. La política de contraseñas (8+)
// está alineada con minimum_password_length de config.toml.

const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

export function emailValido(email: string): boolean {
  return EMAIL_RE.test(email);
}

export const PASSWORD_MINIMO = 8;

export function passwordValida(password: string): boolean {
  return password.length >= PASSWORD_MINIMO;
}
