"""Casos de diálogo e inventario para el borrador de castellano."""
import unittest

from tools.castellano import conv


class CastellanoTest(unittest.TestCase):
    def test_pronouns_keep_shouting_and_sentence_case(self):
        for source, expected in [
            ("¡TE SE HA QUEMAO LA IDEA!", "¡SE TE HA QUEMADO LA IDEA!"),
            ("Me se cae.", "Se me cae."),
            ("¡ME SE CAE!", "¡SE ME CAE!"),
            ("Que te se cae.", "Que se te cae."),
        ]:
            with self.subTest(source=source):
                self.assertEqual(conv(source), expected)

    def test_possessive_and_personal_sus(self):
        for noun in ("gustos", "artículos", "ahorros", "cenizas"):
            with self.subTest(noun=noun):
                self.assertEqual(conv("sus " + noun), "sus " + noun)
        self.assertEqual(conv("¿Pa ver si sus preocupabais?"), "¿Para ver si os preocupabais?")

    def test_gift_vocabulary(self):
        for source, expected in [
            ("copia de seguridá", "copia de seguridad"),
            ("dentro del morral", "dentro de la mochila"),
            ("p’alante", "adelante"),
            ("p'alante", "adelante"),
        ]:
            with self.subTest(source=source):
                self.assertEqual(conv(source), expected)
                self.assertEqual(conv(expected), expected)
