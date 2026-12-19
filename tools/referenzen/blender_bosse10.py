"""Runde 10: Sphinx (Kopf flacher und breiter)."""

_p10 = dict(MODELS)


def sphinx_v9():
    m = _p10["Boss_ClockworkSphinx"][0]()
    for key, bm in m.meshes.items():
        if key[0] in ("kopf",):
            for v in bm.verts:
                v.co.x *= 1.14
                v.co.z = 5.0 + (v.co.z - 5.0) * 0.8 - 0.35
    return m


MODELS.update({"Boss_ClockworkSphinx": (sphinx_v9, 12.5, 12.5)})
