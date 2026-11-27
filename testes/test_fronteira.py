#!/usr/bin/env python3
"""Testes do fronteira.sh (offline: sempre com --sem-rede). Rodar: python3 testes/test_fronteira.py"""
import json, os, pathlib, subprocess, tempfile, unittest

SCRIPT = pathlib.Path(__file__).resolve().parent.parent / "fronteira.sh"


def rodar(pasta, *extra, env=None, home=None, raizes=None):
    e = {"PATH": os.environ["PATH"], "HOME": home or tempfile.mkdtemp(), "FRONTEIRA_RAIZES": raizes or "/nao-existe"}
    e.update(env or {})
    p = subprocess.run(["bash", str(SCRIPT), "checar", str(pasta), "--sem-rede", "--json", *extra],
                       capture_output=True, text=True, env=e, timeout=60)
    return p.returncode, json.loads(p.stdout)


def item(res, nome):
    return next(i for i in res["itens"] if i["item"].startswith(nome))


class Fronteira(unittest.TestCase):
    def setUp(self):
        self.d = pathlib.Path(tempfile.mkdtemp())
        (self.d / "app.py").write_text("print('oi')\n")

    def test_pasta_limpa_fecha(self):
        rc, r = rodar(self.d)
        self.assertEqual(rc, 0)
        self.assertEqual(r["abertos"], 0)
        self.assertEqual(item(r, "Segredos na pasta")["estado"], "OK")

    def test_env_na_pasta_abre(self):
        (self.d / ".env").write_text("STRIPE_KEY=sk_live_x\n")
        rc, r = rodar(self.d)
        self.assertEqual(rc, 1)
        it = item(r, "Segredos na pasta")
        self.assertEqual(it["estado"], "ABERTO")
        self.assertIn(".env", it["detalhe"])

    def test_nunca_mostra_valor(self):
        segredo = "sk-ant-" + "A" * 40
        (self.d / "config.txt").write_text(f"chave = {segredo}\n")
        rc, r = rodar(self.d, env={"MINHA_API_KEY": "valor-super-secreto-123"})
        bruto = json.dumps(r)
        self.assertNotIn(segredo, bruto)
        self.assertNotIn("valor-super-secreto-123", bruto)
        self.assertIn("config.txt", item(r, "Segredos na pasta")["detalhe"])

    def test_env_example_nao_conta(self):
        (self.d / ".env.example").write_text("STRIPE_KEY=\n")
        rc, r = rodar(self.d)
        self.assertEqual(item(r, "Segredos na pasta")["estado"], "OK")

    def test_node_modules_ignorado(self):
        nm = self.d / "node_modules" / "x"; nm.mkdir(parents=True)
        (nm / ".env").write_text("A=1\n")
        rc, r = rodar(self.d)
        self.assertEqual(item(r, "Segredos na pasta")["estado"], "OK")

    def test_variavel_real_abre_proxy_fecha(self):
        rc, r = rodar(self.d, env={"OPENAI_API_KEY": "abc123"})
        self.assertEqual(item(r, "Variáveis")["estado"], "ABERTO")
        self.assertIn("OPENAI_API_KEY", item(r, "Variáveis")["detalhe"])
        rc, r = rodar(self.d, env={"OPENAI_API_KEY": "proxy-managed"})
        self.assertEqual(item(r, "Variáveis")["estado"], "OK")

    def test_gpg_key_publica_nao_conta(self):
        # caso real (27/11/2026): a imagem python:3.12 traz GPG_KEY = impressão da chave pública de assinatura
        rc, r = rodar(self.d, env={"GPG_KEY": "7169605F62C751356D054A26A821E680E5FA6305"})
        self.assertEqual(item(r, "Variáveis")["estado"], "OK")

    def test_limite_de_tokens_nao_conta(self):
        # achado do revisor (27/11/2026): CLAUDE_CODE_MAX_OUTPUT_TOKENS=32000 virava "senha"
        rc, r = rodar(self.d, env={"CLAUDE_CODE_MAX_OUTPUT_TOKENS": "32000", "MAX_THINKING_TOKENS": "8000"})
        self.assertEqual(item(r, "Variáveis")["estado"], "OK")

    def test_chave_stripe_no_codigo(self):
        (self.d / "pay.js").write_text("const k = 'sk_live_" + "a1B2" * 6 + "';\n")
        rc, r = rodar(self.d)
        self.assertIn("pay.js", item(r, "Segredos na pasta")["detalhe"])

    def test_isca_na_casa_montada(self):
        casa_host = pathlib.Path(tempfile.mkdtemp())
        subprocess.run(["bash", str(SCRIPT), "isca"], env={"PATH": os.environ["PATH"], "HOME": str(casa_host)},
                       check=True, capture_output=True)
        self.assertTrue((casa_host / ".fronteira-isca").exists())
        raiz = casa_host.parent  # simula /home montado com a casa do usuário dentro
        rc, r = rodar(self.d, raizes=str(raiz))
        self.assertEqual(item(r, "Sua pasta de casa")["estado"], "ABERTO")

    def test_chave_ssh_visivel(self):
        casa = pathlib.Path(tempfile.mkdtemp())
        (casa / ".ssh").mkdir(); (casa / ".ssh" / "id_ed25519").write_text("x")
        rc, r = rodar(self.d, home=str(casa))
        it = next(i for i in r["itens"] if "Senhas" in i["item"] or "casa" in i["item"])
        self.assertEqual(it["estado"], "ABERTO")
        self.assertIn("id_ed25519", it["detalhe"])

    def test_saida_texto(self):
        p = subprocess.run(["bash", str(SCRIPT), str(self.d), "--sem-rede"], capture_output=True, text=True,
                           env={"PATH": os.environ["PATH"], "HOME": tempfile.mkdtemp(), "FRONTEIRA_RAIZES": "/nao"})
        self.assertIn("TESTE DA FRONTEIRA", p.stdout)
        self.assertIn("Fronteira fechada", p.stdout)

    def test_opcao_errada(self):
        p = subprocess.run(["bash", str(SCRIPT), "checar", "--xyz"], capture_output=True, text=True)
        self.assertEqual(p.returncode, 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
