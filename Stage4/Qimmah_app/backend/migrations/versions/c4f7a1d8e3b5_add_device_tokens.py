"""add device_tokens

Revision ID: c4f7a1d8e3b5
Revises: b9e3a6d2c7f4
"""
import sqlalchemy as sa
from alembic import op

revision = 'c4f7a1d8e3b5'
down_revision = 'b9e3a6d2c7f4'
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        'device_tokens',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('user_id', sa.Integer(),
                  sa.ForeignKey('users.id', ondelete='CASCADE'), nullable=False),
        sa.Column('token', sa.String(512), nullable=False, unique=True),
        sa.Column('language', sa.String(2), nullable=False),
        sa.Column('updated_at', sa.DateTime(), nullable=False),
    )
    op.create_index('ix_device_tokens_user_id', 'device_tokens', ['user_id'])


def downgrade():
    op.drop_table('device_tokens')
