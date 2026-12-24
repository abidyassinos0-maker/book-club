export const API_URL = import.meta.env.VITE_API_URL ?? "http://localhost:8080";

/** Send a request to the Book Club API and return its JSON response. */
export async function apiRequest(
  path,
  options = {},
  token = sessionStorage.getItem("bookclub.accessToken"),
) {
  const multipart = typeof FormData !== "undefined" && options.body instanceof FormData;
  const headers = {
    ...(options.body && !multipart ? { "Content-Type": "application/json" } : {}),
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...options.headers,
  };
  const response = await fetch(`${API_URL}${path}`, { ...options, headers });

  if (!response.ok) {
    let message = "La requête a échoué.";
    try {
      const body = await response.json();
      message = body.message || message;
    } catch {
      // Some error responses do not contain JSON.
    }
    throw new Error(message);
  }

  if (response.status === 204) return null;
  return response.json();
}
