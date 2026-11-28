"""Fails if a rendered manifest has a label value that Kubernetes would refuse.

kubeconform does not check label values, and the API server refuses the whole release.
"""

import re
import sys
from collections.abc import Iterator
from typing import Any

import yaml

VALID_VALUE = re.compile(r"(([A-Za-z0-9][-A-Za-z0-9_.]*)?[A-Za-z0-9])?")
MAX_LENGTH = 63


def labels(document: dict[str, Any]) -> Iterator[tuple[str, str]]:
    template = document.get("spec", {}).get("template", {})
    for metadata in (document.get("metadata", {}), template.get("metadata", {})):
        yield from (metadata.get("labels") or {}).items()


def main(path: str) -> int:
    with open(path) as stream:
        documents = [document for document in yaml.safe_load_all(stream) if document]
    invalid = [
        f"{document['kind']}/{document['metadata']['name']}: {key}={value}"
        for document in documents
        for key, value in labels(document)
        if len(str(value)) > MAX_LENGTH or not VALID_VALUE.fullmatch(str(value))
    ]
    for line in invalid:
        print(f"invalid label value: {line}", file=sys.stderr)
    print(f"labels: {len(documents)} resources checked")
    return 1 if invalid else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
