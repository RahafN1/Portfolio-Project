"""allow changing the username only once

Revision ID: c9e5a1b3d7f2
Revises: b8d4f0a2c6e1
"""
import sqlalchemy as sa
from alembic import op

revision = 'c9e5a1b3d7f2'
down_revision = 'b8d4f0a2c6e1'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('users', sa.Column('usernameChanged', sa.Boolean(), nullable=False,
                                     server_default=sa.false()))


def downgrade():
    op.drop_column('users', 'usernameChanged')