import pytest
from backend.models.submission import ProductSubmission


def test_payload_valide():
    from backend.routes.submissions import SubmissionIn
    s = SubmissionIn(name="Test Produit", barcode="1234567890123")
    assert s.name == "Test Produit"
    assert s.processing_level is None


def test_payload_refuse_nom_trop_court():
    from backend.routes.submissions import SubmissionIn
    from pydantic import ValidationError
    with pytest.raises(ValidationError):
        SubmissionIn(name="A")