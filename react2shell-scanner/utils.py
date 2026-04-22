"""
Utility functions for React2Shell scanner
"""

import random
import string
import time


class Color:
    """ANSI color codes for terminal output"""
    RED = '\033[91m'
    GREEN = '\033[92m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    MAGENTA = '\033[95m'
    CYAN = '\033[96m'
    WHITE = '\033[97m'
    BOLD = '\033[1m'
    END = '\033[0m'


def generate_unique_id() -> str:
    """
    Generate unique marker ID for tracking authorized tests

    Returns:
        Unique identifier string (format: timestamp-random)
    """
    random_part = ''.join(random.choices(string.ascii_lowercase + string.digits, k=8))
    timestamp_part = str(int(time.time()))[-6:]
    return f"{timestamp_part}-{random_part}"


def add_tracking_params(url: str, unique_id: str) -> str:
    """
    Add tracking querystring parameters for authorized security testing

    This allows monitoring tools and defense layers to identify authorized tests.

    Args:
        url: Original URL
        unique_id: Unique test identifier

    Returns:
        URL with tracking parameters appended
    """
    separator = '&' if '?' in url else '?'
    tracking_param = f"sec_team=authorized_test&test_id={unique_id}"
    return f"{url}{separator}{tracking_param}"
